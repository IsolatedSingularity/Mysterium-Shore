# R3 entrance seam closure

Disposition: **PASS to next phase gate; R4 NOT OPEN**. Browser independent review
and canonical integration remain outstanding. No artistic successor is authorized.

Start: `f82db525c6eedd9f57e4d68bcb2e9a952c641d41` on
`codex/r3-technical-close`. Repair checkpoint:
`42448ac45066102a74a7404ac5f83d49f8520a5c`.
Canonical remains `1133bcbca6ab3b2333178669849ccc15a8dd66b0`.
The subsequent evidence commit is identified by Git history and the handoff.

## Scope and diagnosis

Hybrid verification of a mechanical repair. BASELINE: starting HEAD and immutable
R3 approved packet. PRESERVE: authored stairs, route, support ramp, water, road
endpoint, lighthouse, controller and rendering. MODIFY: local entrance interference.
FORBID: tolerance changes, teleports during route certification, wider stairs and
successor art. ACCEPTANCE VIEWS: down, left return, right return, nearby gallery.
STOP CONDITION: technical PASS with no material visible change, otherwise review.
Zones: chasm_rim/descent_gallery; C0/C1/C2/C3/C6/C9 ownership, traversal, recovery,
presentation and performance. User explicitly authorized the local shared-rim repair.

The original full-route failure reproduced at `(-3.044430,0.552035,142.4472)`
against the headland lip, targeting `(-3.048434,-0.201758,142.0872)`.
Contact inspection exposed coincident throat/skirt lip, entrance guard-box overshoot,
and the final rotated road box protruding under the curved gallery.

`src/world/abyss_system.gd` beds the shared lip beneath existing treads. Visible
face changes are confined to the upper 0.5 m band; the hidden throat retains its
regular grid for the water adapter. Only six original zero-height throat entries
move. The last road box is partitioned outside existing gallery support footprints;
the preceding 63 boxes remain exact. `src/world/descent_route.gd` aligns four
entrance guard boxes with existing rail miters. No authored rail/tread redesign.
Godot [polygon clipping APIs](https://docs.godotengine.org/en/4.7/classes/class_geometry3d.html)
inform the convex subtraction; no new dependency or global physics setting.

## Verification and preservation

- Exact `--lane=-1.65 --sprint`: PASS at unchanged 0.24 m tolerance, normal spawn,
  all flights, submerged entry, dry return and road return, without P/R/teleport.
  Center, right sprint and bounded jump regressions also PASS.
- 1,920 floor rays and 484 bearing contacts PASS. Route, gallery deck/support,
  collars, red water and drowned support hashes remain exact. Only four guard
  records change. Of 600,996 rail-assembly entries, 69 bearing-derived entries
  differ by at most 0.146 mm from intersection rounding; all others are exact.
- Ten fresh injected physical-key P/R ordinary/underwater/recovery/aftermath cases
  PASS. Earlier ritual-window, launcher/mouse and full ritual evidence is reused
  transparently from the preceding closure, not claimed as rerun or human input.
- Import/parser, static 8/8 and Python 78 tests (2 skipped) PASS. Real-clock
  1,440-frame entry/landing/basin p95: 6.859/5.596/5.560 ms; no frame over 16.67 ms.
  This sanity sample does not retire existing scene-wide 144-fps stretch debt.
- Same-camera stills inspected: down changes 1,099/129,600 pixels (0.848%);
  both return views and nearby view are pixel-identical. Four-second staged walking
  comparison and temporal samples inspected. No material architecture change or
  new artistic acceptance; no subjective audio listening claimed.

## Retained limitation and rejected attempts

Supplemental dense point rays retain **one miss out of 5,185**, at
`(-2.099407,141.0)` in XZ between road hulls. All four 1 mm neighboring rays hit;
all 25 actual-player capsule support samples at/around it stay grounded. This is
explicitly **DEFER nonblocking numerical point-ray seam**, not a passing ray test
or an exposed visual hole. Continuous player routes pass. A 0.1 mm hull overlap
closed the ray miss but restored the entrance snag and was rejected. Margin changes
did not fix the ray and were reverted. Earlier bevel, polygon decomposition and
hidden-grid retriangulation attempts were also rejected; failure evidence remains.

Evidence: [packet](reviews/r3-entrance-seam/README.md),
[fixed comparison](reviews/r3-entrance-seam/comparison.png),
[motion](reviews/r3-entrance-seam/walking-comparison.mp4), and provenance manifest.
Historical approvals and closure records remain untouched. Handoff: **Browser
coordinator / Astra High recommended / SAME CHAT**, independent review then
canonical integration; no R4 implementation.

The metadata validator now permits PASS with successor authorization withheld;
authorization still requires PASS. A focused regression test guards this distinction.
