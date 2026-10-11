# Visual baseline records — v1

Current scoped acceptance (2026-10-11):
[`r1-heavy-080-approved-20261011/record.json`](r1-heavy-080-approved-20261011/record.json).
The heavy taper and 0.80 dithering are approved and frozen. Motion is only
provisionally accepted; R1 technical closure passed in
[`../R1_FOCUSED_REPAIR_2026_10_11.md`](../R1_FOCUSED_REPAIR_2026_10_11.md).
The immutable record below predates that technical repair and uses
a fresh timestamped capture with states/pixels identical to the approved packet;
it does not rewrite historical manifests or claim retrospective metadata.

Historical context: at reset anchor `8ff2b10497bc56b90a4d3307a9ee37ac0ec36e95`, **no complete R1 visual
baseline is accepted**. The fifth candidate awaits the user; E16 is an upper
artistic bracket, not an accepted implementation (`../roadmap_status.json`).
This directory intentionally contains no invented acceptance or fabricated frames.

`tools/qa/visual_review.py` is the executable v1 metadata contract, using only the
Python standard library. It never launches Godot, rewrites records, records an
approval, or advances a phase. A passing record validates declarations and PNG
container structure/dimensions; it does NOT authenticate user decisions, bind
images cryptographically to source, decode pixels, detect black frames, verify
runtime control values or judge appearance. Agents must inspect the actual images,
source diff, capture log and referenced user decision. Do not oversell this guard.

## Packet structure

An accepted packet is `docs/visual_baselines/<id>/record.json` plus its `images/`.
Candidates use new `artifacts/qa/visual/<run-id>/` directories. Image paths are
relative to the JSON's directory; absolute paths, parent traversal and escaping
symlinks are rejected. PNGs must match the declared viewport and be at most 8 MiB
each. Keep originals; HTML embeds copies and refuses to overwrite an existing file.

The JSON must contain exactly these fields (no omitted or unknown fields):

| Field | Shape/meaning |
| --- | --- |
| `schema_version` | Integer `1` |
| `id`, `baseline_id` | Unique readable ID; parent packet ID or `null` for first proposal |
| `phase`, `work_type` | `R1` etc.; `deterministic`, `perceptual` or `hybrid` |
| `source` | `commit` (full Git commit), `clean` (`true`), `run_id`, timezone-aware `captured_at`; these describe the capture-time source, NOT a later sealing commit |
| `capture` | `engine`, `renderer`, `viewport` `[width,height]`, versioned `recipe`, integer `random_seed`, explicit `time_policy` |
| `properties` | Nonempty map of resolved named controls AND frozen visual/implementation identities; include source-owner locations in descriptive entries |
| `scope` | Exact request/reference `request`, authorized property-name list `modify`, inherited plus new prohibition list `forbid` |
| `views` | 1–32 entries: `id`, relative PNG `image`, `camera`, nonempty `state` |
| `technical` | `status`: `not_run`, `cheap_pass`, `full_pass` or `failed`; `evidence`: actual checks or reason not run |
| `visual` | `status`: `unreviewed`, `accepted` or `rejected`; `reviewer` and `decision_ref` are null until a real user decision |

A camera has exactly `transform`, `fov`, `near`, `far`. Transform is 12 numbers:
Godot basis x.xyz, y.xyz, z.xyz, then world eye origin.xyz. Lens angles are degrees;
near/far and eye origin use the runtime's render-space convention. `state` records
actual acquisition/progression, ritual age, flood height and deterministic ticks,
plus relevant visibility/postprocess settings. State keys belong to the named recipe.
Never leave out a relevant changing input merely to make two packets compare.

Example property inventory, NOT actual accepted values:

```json
{
  "placement.offshore_m": 950000,
  "placement.lateral_m": 0,
  "presentation.apparent_scale": 4.8,
  "shape.local_dimensions": {"foundation_radius": 14000, "spine_length": 24000},
  "shape.silhouette": "describe exact approved profile and reference view",
  "shape.crown": "record all resolved dimensions, not this placeholder",
  "surface.identity": "record owning materials and preserved treatment",
  "gaze.mechanism": "record owning pose mapping and its fixed constraints"
}
```

Expand this inventory from actual source before use. The example is incomplete and
must not be copied as a real baseline. Coordinate-valued “mass” means preserved
local dimensions/profile, not an unspecified shader multiplier. All unlisted changes
remain forbidden by the agent contract even if the metadata cannot detect them.

## Commands and decisions

```sh
python -m unittest discover -s tools/qa -p test_visual_review.py
python tools/qa/visual_review.py check path/to/record.json
python tools/qa/visual_review.py preview path/to/proposal.json --out artifacts/qa/visual/proposal.html
python tools/qa/visual_review.py compare path/to/baseline.json path/to/candidate.json --out artifacts/qa/visual/pair.html
```

For an explicitly unaccepted bracket, add `--reference-only` to `compare`. The
packet is prominently labelled REFERENCE ONLY; this does not bypass camera/state,
property-scope or inherited-prohibition checks. With no reconstructable comparator,
use a single `preview` and disclose the missing baseline. Never invent old settings.

Comparisons require the same property inventory, recipe, engine, renderer, viewport,
seed/time policy, view IDs and numeric cameras/states. Every changed property must
be in the candidate's `scope.modify`, with a fresh record/run ID and the correct
`baseline_id`. A frozen silhouette string is a human invariant, not a mesh proof.
Camera/renderer/recipe migrations need separately labelled previews and review,
not a force flag that makes unmatched evidence look comparable.

When the user explicitly approves the full packet scope, a coordinator records
`visual.status = accepted`, `reviewer = user`, and `decision_ref` pointing to the
exact decision (date plus message/retained note, named packet/views/properties).
Minimum safety checks must be recorded first. Commit the packet once, then treat
it as immutable; successor records refer back to it. Preserve rejected evidence in
its candidate branch/archive. Partial approval remains a scoped decision note,
not a blanket accepted flag. The tool itself provides no acceptance command.

A visual acceptance may precede full technical QA. `cheap_pass` is not `full_pass`,
and neither is roadmap PASS. Motion acceptance must reference the reviewed clip
or sequence; this first offline tool builds still-image sheets only.
