"""Offline visual-review packets. Validates declarations, never artistic acceptance.

Python standard library only. Does not run Godot, change records, or promote a phase.
See docs/VISUAL_WORKFLOW.md and docs/visual_baselines/README.md for the v1 contract.
"""
from __future__ import annotations

import argparse
import base64
from datetime import datetime
import html
import json
from pathlib import Path, PurePosixPath
import re
import struct
import sys
import zlib


class ReviewError(ValueError):
    """A record or comparison is unsafe or incomplete."""


def require(condition, message):
    if not condition:
        raise ReviewError(message)


def text(value):
    return isinstance(value, str) and bool(value.strip())


def fields(value, names, label):
    require(isinstance(value, dict) and set(value) == set(names.split()),
            f"{label}: expected exactly {names}")


def canonical(value):
    return json.dumps(value, sort_keys=True, allow_nan=False, separators=(",", ":"))


def unique_strings(value, label):
    require(isinstance(value, list) and all(text(x) for x in value), f"{label}: expected strings")
    require(len(value) == len(set(value)), f"{label}: duplicate entries")


def number(value):
    return type(value) in (int, float)


def png(path, relative, dimensions):
    require(text(relative) and "\\" not in relative and ":" not in relative,
            "image: use a relative POSIX path")
    rel = PurePosixPath(relative)
    require(not rel.is_absolute() and ".." not in rel.parts, "image: path escapes packet")
    target = (path.parent / relative).resolve()
    require(target.is_relative_to(path.parent.resolve()), "image: symlink escapes packet")
    require(target.is_file() and target.stat().st_size <= 8 * 1024 * 1024,
            "image: missing or exceeds 8 MiB")
    data = target.read_bytes()
    require(data.startswith(b"\x89PNG\r\n\x1a\n"), "image: not PNG")
    offset, kinds = 8, []
    while offset < len(data):
        require(offset + 12 <= len(data), "image: truncated PNG chunk")
        size = struct.unpack(">I", data[offset:offset + 4])[0]
        kind = data[offset + 4:offset + 8]
        end = offset + 12 + size
        require(end <= len(data), "image: truncated PNG payload")
        payload = data[offset + 8:end - 4]
        require(zlib.crc32(kind + payload) == struct.unpack(">I", data[end - 4:end])[0],
                "image: PNG CRC mismatch")
        if not kinds:
            require(kind == b"IHDR" and size == 13, "image: invalid PNG header")
            require(list(struct.unpack(">II", payload[:8])) == dimensions,
                    "image: dimensions differ from capture viewport")
        kinds.append(kind)
        offset = end
        if kind == b"IEND":
            require(size == 0 and offset == len(data), "image: invalid PNG end")
            break
    require(kinds.count(b"IHDR") == 1 and b"IDAT" in kinds and kinds[-1] == b"IEND",
            "image: incomplete PNG")
    return data


def no_duplicates(pairs):
    result = {}
    for key, value in pairs:
        require(key not in result, f"duplicate JSON key: {key}")
        result[key] = value
    return result


def load(path):
    path = Path(path)
    record = json.loads(path.read_text(encoding="utf-8"), object_pairs_hook=no_duplicates)
    canonical(record)  # Reject NaN/Infinity, including nested properties/state.
    fields(record, "schema_version id baseline_id phase work_type source capture properties scope views technical visual", "record")
    require(type(record["schema_version"]) is int and record["schema_version"] == 1, "unsupported schema_version")
    require(text(record["id"]) and re.fullmatch(r"[a-zA-Z0-9_.-]+", record["id"]), "invalid id")
    require(record["baseline_id"] is None or text(record["baseline_id"]), "invalid baseline_id")
    require(text(record["phase"]) and re.fullmatch(r"R\d+", record["phase"]), "invalid phase")
    require(record["work_type"] in ("deterministic", "perceptual", "hybrid"), "invalid work_type")
    source = record["source"]
    fields(source, "commit clean run_id captured_at", "source")
    require(text(source["commit"]) and re.fullmatch(r"[0-9a-f]{40}", source["commit"]), "source: exact commit required")
    require(source["clean"] is True and text(source["run_id"]), "source: clean captured checkout/run required")
    require(text(source["captured_at"]), "source: captured_at required")
    require(datetime.fromisoformat(source["captured_at"].replace("Z", "+00:00")).utcoffset() is not None,
            "source: timestamp requires timezone")
    cap = record["capture"]
    fields(cap, "engine renderer viewport recipe random_seed time_policy", "capture")
    require(all(text(cap[k]) for k in ("engine", "renderer", "recipe", "time_policy")), "capture: missing identity/recipe")
    require(isinstance(cap["viewport"], list) and len(cap["viewport"]) == 2
            and all(type(x) is int and 0 < x <= 8192 for x in cap["viewport"]), "invalid viewport")
    require(type(cap["random_seed"]) is int, "capture: random_seed must be an integer")
    require(isinstance(record["properties"], dict) and record["properties"]
            and all(text(k) for k in record["properties"]), "properties: nonempty named snapshot required")
    scope = record["scope"]
    fields(scope, "request modify forbid", "scope")
    require(text(scope["request"]), "scope: exact request/reference required")
    unique_strings(scope["modify"], "scope.modify")
    unique_strings(scope["forbid"], "scope.forbid")
    require(set(scope["modify"]) <= set(record["properties"]), "scope: unknown modified property")
    fields(record["technical"], "status evidence", "technical")
    require(record["technical"]["status"] in ("not_run", "cheap_pass", "full_pass", "failed"), "invalid technical status")
    require(text(record["technical"]["evidence"]), "technical: describe checks or why not run")
    visual = record["visual"]
    fields(visual, "status reviewer decision_ref", "visual")
    require(visual["status"] in ("unreviewed", "accepted", "rejected"), "invalid visual status")
    if visual["status"] == "unreviewed":
        require(visual["reviewer"] is None and visual["decision_ref"] is None, "unreviewed record cannot claim a decision")
    else:
        require(visual["reviewer"] == "user" and text(visual["decision_ref"]), "visual decision requires user evidence")
    if visual["status"] == "accepted":
        require(record["technical"]["status"] in ("cheap_pass", "full_pass"), "accepted visual needs minimum safety checks")
    views = record["views"]
    require(isinstance(views, list) and 0 < len(views) <= 32, "views: expected 1-32 entries")
    seen = set()
    for view in views:
        fields(view, "id image camera state", "view")
        require(text(view["id"]) and view["id"] not in seen, "view: empty/duplicate id")
        seen.add(view["id"])
        camera = view["camera"]
        fields(camera, "transform fov near far", "camera")
        require(isinstance(camera["transform"], list) and len(camera["transform"]) == 12
                and all(number(x) for x in camera["transform"]), "camera: 12 numeric transform components required")
        require(all(number(camera[k]) for k in ("fov", "near", "far"))
                and 0 < camera["fov"] < 180 and 0 < camera["near"] < camera["far"], "camera: invalid lens")
        require(isinstance(view["state"], dict) and view["state"], "view: explicit simulation state required")
        png(path, view["image"], cap["viewport"])
    return record


def compare(base, candidate, reference_only=False):
    require(reference_only or base["visual"]["status"] == "accepted", "baseline not accepted; use --reference-only for an explicit non-accepting comparison")
    require(candidate["baseline_id"] == base["id"], "candidate references a different baseline")
    require(candidate["id"] != base["id"] and candidate["source"]["run_id"] != base["source"]["run_id"], "candidate must have fresh record/run IDs")
    require(candidate["phase"] == base["phase"], "phase mismatch")
    require(canonical(candidate["capture"]) == canonical(base["capture"]), "capture contract mismatch; do not silently reframe")
    require(set(base["properties"]) == set(candidate["properties"]), "property inventory changed; migrate separately")
    changes = sorted(k for k in base["properties"] if canonical(base["properties"][k]) != canonical(candidate["properties"][k]))
    require(set(changes) <= set(candidate["scope"]["modify"]), "frozen property changed: " + ", ".join(sorted(set(changes) - set(candidate["scope"]["modify"]))))
    require(set(base["scope"]["forbid"]) <= set(candidate["scope"]["forbid"]), "inherited prohibitions removed")
    left = {v["id"]: v for v in base["views"]}
    right = {v["id"]: v for v in candidate["views"]}
    require(left.keys() == right.keys(), "acceptance view set changed")
    for name in left:
        for key in ("camera", "state"):
            require(canonical(left[name][key]) == canonical(right[name][key]), f"{name}: {key} mismatch")
    return changes


def packet(paths, records, out, reference_only=False):
    changes = compare(*records, reference_only) if len(records) == 2 else []
    label = "REFERENCE ONLY" if reference_only else "USER VISUAL REVIEW"
    parts = ["<!doctype html><meta charset='utf-8'><title>Visual review</title>",
             "<style>body{font:16px sans-serif;margin:24px}section{display:flex;gap:16px}figure{margin:0;flex:1;min-width:0}img{width:100%;image-rendering:pixelated}pre{white-space:pre-wrap}</style>",
             f"<h1>{label}</h1><p>No automatic acceptance. Declarations are not verified runtime truth.</p>",
             "<p>Declared changed properties: " + html.escape(", ".join(changes) or "none / initial proposal") + "</p>"]
    mappings = [{v["id"]: v for v in r["views"]} for r in records]
    for view in records[0]["views"]:
        parts.append("<h2>" + html.escape(view["id"]) + "</h2><section>")
        for path, record, mapping in zip(paths, records, mappings):
            data = png(Path(path), mapping[view["id"]]["image"], record["capture"]["viewport"])
            image = base64.b64encode(data).decode("ascii")
            parts.append("<figure><figcaption>" + html.escape(record["id"]) + "</figcaption><img alt='Renderer capture' src='data:image/png;base64," + image + "'></figure>")
        parts.append("</section>")
    for record in records:
        parts.append("<details><summary>Metadata: " + html.escape(record["id"]) + "</summary><pre>" + html.escape(json.dumps(record, indent=2)) + "</pre></details>")
    out = Path(out)
    out.parent.mkdir(parents=True, exist_ok=True)
    with out.open("x", encoding="utf-8") as stream:  # Never overwrite a baseline or prior packet.
        stream.write("\n".join(parts))


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("check", "preview", "compare"))
    parser.add_argument("records", nargs="+", type=Path)
    parser.add_argument("--out", type=Path)
    parser.add_argument("--reference-only", action="store_true")
    args = parser.parse_args(argv)
    try:
        require(len(args.records) == (2 if args.action == "compare" else 1), "wrong number of records")
        require(not args.reference_only or args.action == "compare", "--reference-only requires compare")
        require((args.out is not None) == (args.action != "check"), "preview/compare require --out; check forbids it")
        records = [load(p) for p in args.records]
        if args.action != "check":
            packet(args.records, records, args.out, args.reference_only)
        print("RECORDS_VALID" if args.action == "check" else "REVIEW_PACKET_READY; NOT VISUAL_ACCEPTANCE")
        return 0
    except (OSError, ValueError, TypeError, KeyError, struct.error) as error:
        print(f"VISUAL_REVIEW_ERROR: {error}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
