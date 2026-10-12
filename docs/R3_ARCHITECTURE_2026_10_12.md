# R3 descent architecture candidate

REVISE current phase. Stop at USER VISUAL REVIEW, not R3 PASS.
Codex / Astra Medium requested / NEW CHAT. Runtime does not independently expose
the active model/effort. Continue review and the subsequent technical gate in
Codex / Astra Medium / SAME CHAT if context remains usable.

## Baseline and scope

Starting HEAD: `1133bcbca6ab3b2333178669849ccc15a8dd66b0`. Fresh `git fetch origin`
confirmed identical canonical `agent/roadmap-baseline` and R2 closure heads.
One worktree, no running Godot process at entry. Created
`codex/r3-gallery-architecture` in the existing root; all pre-existing untracked
documents and UID files retained. No canonical merge or R4 work.

Hybrid, focused builder in `src/world/descent_route.gd`. Zones: `chasm_rim`,
`descent_gallery`, existing `red_chamber` connection. Contracts C0/C1/C3/C6;
preserve C2/C4/C5/C8 and leave the full C9 measurement for technical closure.

- BASELINE: R2 accepted decision `visual_baselines/r2-integrated-approved-20261012/decision.json`,
  R2 closure report, and fresh baseline views from unchanged `1133bcb` runtime.
- PRESERVE: 642 route points, sixteen flights/landings, 112 m depth, smooth
  support and original guards; excavation/collars, drowned stairs, basin,
  ritual/audio, lighthouse, water, forest, player, camera and renderer.
- MODIFY: bearing frames/stringers; visible tread edges; service cable/lamp
  attachments; terminal landing perimeter and connection framing.
- FORBID: different staircase, enlarged excavation, basin reconstruction,
  new horror/audio, new dependencies, camera/FOV compensation or broad framework.
- ACCEPTANCE VIEWS: rim, upper, middle landing, lower, basin connection,
  upward and supplementary bearing/entry-return views; short InputMap clips.
- STOP: one candidate and one bounded bearing/hardware correction, then user
  review. No artistic acceptance inferred from test results.

## References and decisions

- [K60 stringer stairs](https://www.k60-gitterroste.de/en/staircases/stringer-stairs/):
  inspected its actual product photograph in browser. Flat side members carry
  treads; rails attach to those members. Use 0.42 m-deep side and middle stringers
  for this unusually broad existing 4.4 m gallery, with steel nosings and toe plates.
  The retained route has shallow, long treads and is not a standard stair pitch.
- [Pacific Stair S600 details](https://pacificstair.com/s600-series-grating-stair-stapled/):
  retrieved the manufacturer's stair/landing detail document; web screenshot
  retrieval was incomplete, so no claim of inspecting every drawing.
- [Meka cable ladder supports](https://meka.eu/en/how-to-attach-brackets-to-a-cable-ladder/):
  inspected the installed-tray photo and bracket illustration. A service route
  needs actual rungs, support arms and attachments, not hovering lines.
- [Fortis shaft feeder installation](https://fortiscorporation.com/project/shaft-bracket-feeder-cable/):
  inspected installation and close-up cleat photographs. Distinct parallel
  feeders fasten to common cross-members. Adopt this construction language for
  a paired, clamped route, with branch drops to the existing light fixtures.
- [Eye Lighting Passlight](https://eyelighting.com.au/products/passlight/):
  manufacturer describes protected luminaires for mine and industrial walkways.
  Retain the game's sparse existing lamp cadence, energy and range; add visible
  mounting posts, hoods and electrical drops. Do not emulate modern mine brightness.
- [Kenney Industrial](https://kenney.nl/assets/city-kit-industrial/): CC0 listing
  and product image inspected. Whole stylized factory buildings do not fit this
  curved excavation or its existing materials. No new external assets admitted.
- Exact [Godot 4.7 SurfaceTool](https://docs.godotengine.org/en/4.7/classes/class_surfacetool.html)
  and [Geometry3D](https://docs.godotengine.org/en/4.7/classes/class_geometry3d.html)
  references: batched static geometry and ray/triangle intersection, no physics
  or rendering migration. Reference images were viewed, not redistributed.

## Implementation

The original tread strips, route samples and collision remain. Side plate
stringers and a middle stringer carry the broad tread field. Cross-members and
paired triangular brackets span the full width at roughly 5 m intervals and at
landing boundaries. Short bearing ties join both bracket planes under all three
stringers. The rim threshold bears into the unexcavated headland.

Upper and lower bedded shoes intersect actual visible rock/collar triangles;
bolt heads sit forward of the struck face. Two original rays crossed open edges
of R2's recessed wall panels. The bounded correction offsets only those anchors
one metre along the route onto intact facing; no wall geometry is changed.

Twenty-four arbitrary hanging paths are removed. Two feeders now run from the
rim cabinet along a clamped ladder tray outside the wall guard. Short drops feed
mounted lamps. The terminal cable crosses under the platform and joins the exact
existing drowned-stair cable endpoint. It never crosses the walking surface.
The terminal slab retains its dimensions and collision. New perimeter guards
leave its original 3.2 m stair mouth open and align with the drowned stair rails.

The shallow stair pitch, dark materials, rust texture and oppressive scale remain.
This is visual structural reasoning, not certified real-world structural design.

## Verification and evidence

The final review packet and machine-readable results are under
`reviews/r3-gallery/`. Source checkpoint and all evidence hashes are recorded
in its provenance file. Final publication HEAD is given in the chat handoff.

Final capture source: `357aec307ab7e47ad59b12f5f34d9a3abc7f5773`.
Final results: static validator 8/8; unrestricted import clean; safety PASS
(1,920 coverage rays, 484 bearing contacts, full station accounting); matched
camera/FOV checks across 12 stills; identical repeated upper view. All 701
recorded motion samples report grounded contact. The 44.48 s silent H.264 clip
decodes successfully. Only `src/world/descent_route.gd` differs among runtime
sources, shaders, assets and project configuration compared with baseline.
Nearby lighting pixels can change with the authorized gallery fixture relocation;
source preservation is not a claim of universal pixel identity.

Cheap gate: import/parser sanity; 1,920 vertical floor probes across center and
both edge lanes; 484 independent plane/barycentric bearing-contact checks;
complete frame-station accounting. Baseline/candidate hashes compare route,
smooth support, existing guards, collars, throat/facing, water mesh and submerged
stair collision. Three short ordinary-input down/up samples include a landing
and the terminal dry-stair join. These are not full-route certification.

Baseline/candidate stills share exact cameras, fixed 48 s sea/weather settings,
69-degree FOV, 480x270 and frozen shader TIME. Repeated upper-view PNG hashes are
identical. Supplemental side/upward/entry-return views were added to both runs;
the original views were retained without reframing. Motion uses production
InputMap/controller/Jolt with staged starts per segment; no teleport within a
segment. The clip is silent (Dummy audio); no subjective listening claim.

Reproduce with the approved `.tools/godot/Godot_v4.7.1-stable_win64_console.exe`
and `--path . --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 60
--script res://tests/integration/r3_gallery_preview.gd`; set `SHORE_R3_OUT` to a
fresh absolute directory and `SHORE_CAPTURE_COMMIT` to the source SHA. Append
`-- --motion` for the short route recording. Safety uses `--headless --path .
--script res://tests/integration/r3_gallery_safety.gd`, with absolute output
`SHORE_R3_RESULT` and `SHORE_R3_BASELINE` pointing to the retained baseline JSON.
The packaging script takes `--baseline`, `--candidate`, `--motion`, and a fresh
`--out` directory; it uses the already available QA Pillow/FFmpeg tools.

Initial sandboxed runtime launches crashed before engine startup. Authorized
unsandboxed launches succeed. Two inferred GDScript types and an unavailable
test-only closest-point method were corrected before final verification. The
first visual run logged two missing bearings despite its preview PASS banner;
that run is rejected. Final acceptance requires clean logs as well as banners.

## Limits and next gate

Visual status: candidate only. Support details are intentionally dark and some
are best read in the upward view; image evidence cannot certify perceived
structural credibility. The user remains the authority on architecture and mood.
No extended artistic search, new audio or lighting brightening was performed.

After explicit visual approval, freeze this packet, then run full descent/return,
center/edge lanes, sprint, bounded jump-spam and representative real-clock
performance. Also exercise ritual/reset with the changed gallery lamps/guards.
Do not claim R3 PASS until both visual and technical gates close.
