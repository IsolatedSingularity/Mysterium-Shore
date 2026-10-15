# R3 Nihei spatial comparison, 2026-10-15

**REVISE current phase. R3 ARTISTIC HOLD; R4 BLOCKED.** This study supplies two temporary architectural organizations and their failures. Neither is a production-ready layout or accepted art. Prefer **B's continuous shaft structure as a direction**, subject to Jeff's choice and a contact-safe redesign of its flagged members. Do not build finished architecture from either present blockout.

[Interactive atlas and complete review](review.html) · [Native decision pair](decision-pair.png) · [Scaled plan](plan.png) · [Sections](sections.png) · [Axonometric](axonometric.png) · [Exact fit findings](fit-checks.json).

Static diagrams and gameplay images were visually inspected. Browser interaction with the optional HTML atlas could not be verified in this environment. See [review protocol and reproduction](PROTOCOL.md) for scope, capture recipes and evidence limitations.

## Two spatial alternatives

**A, east twin chamber.** Retains the researched later-east azimuth 1.10, but tests an inward-built, 24 m deep chamber with its front at radius 62 m, floor -88 m, a 34 m high principal space and a smaller elevated service compartment. This is explicitly a different envelope from the rejected radius-86 C collector, not a successful reuse of C's safety result. The historical outward recess remains unapproved and is not excavated here. Thick lateral webs, a machine seat, shared lifting runways and three deep corbels are intended to make a single embedded civil space. The retained bay-01 pressure line feeds the seated machine and reconnects below. One bounded artistic correction opens the initially solid north wall between piers. The corrected view reveals more interior, but ordinary .81 vision still encounters the underside and a cropped room above the route. It remains an isolated destination more than a shaft-wide architectural system.

**B, shaft-integrated pressure buttress.** A continuous principal battered support at azimuth 1.48, with a smaller secondary web at 1.98, follows the surveyed widening shaft. Unequal open courts occupy depths 25–39 and 54–89 m, with a lower manifold at 111 m. The principal support sits 24 m inside the surveyed wall. A circumferential branch feeds one seated pressure machine; a lower drain returns to the retained pressure system. Courts, lifting space, wall ties and human-scale rails share this structure. The central void remains open. This is a vertical organization encountered at several elevations, not another collector translation. In actual views its main support is more continuous than A's room, but the existing eight racks and four collector tiers still compete with it. It does **not yet read as convincing finished megastructure**.

The intended hierarchy is source → retained descending pressure line → supported machine → lower collection/discharge, with lifting and human maintenance access subordinate to it. Connectivity is a spatial proposal, not a hydraulic simulation. Exact four principal connection endpoints now match runtime positions; believable junction artwork, internal passages, actual load capacity and production collision are unverified. These proxies cannot establish those qualities.

## Survey and ownership

[survey.json](survey.json) records 642 route points, 242 paired support stations / 484 bearing locations, 294 industrial mounts, 24 pressure-line polylines, assembly bounds, terrain-edge samples and 63 horizontal wall contours. The actual visible facing plus intact fracture panels are intersected by horizontal planes and radial rays. The top contour is at -0.51 m, below entrance clipping; it is not the exact rim. The upper 125 m is displayed, while the shaft continues to its 310 m sump. The 112 m route makes 1.35 turns. Collars remain at depths 4–9.5, 46–51.5 and 94–99.5 m; rest water is -114.5 m.

| Owner | Architectural role | Treatment |
|---|---|---|
| `descent_route.gd`: gallery, support, rails, collars, bearings | Protected circulation and real rock contacts | Every existing mesh/collider retained exactly |
| `abyss_system.gd`: facing, throat, headland; `ritual_breakoff.gd` | Terrain enclosure, water boundary, upper fracture region | A/B do not alter them |
| `PressureBay01/Services1` | Dominant retained pressure line, mixed service geometry | Retained, exact line positions surveyed |
| `CollectorTier02/Services2` | Ring pipes, trays **and structural brackets** | Entire batch retained; no arbitrary service deletion |
| Other pressure bays, collector tiers, bridges, lower hall | Existing installation and machinery network | Retained, including lights and acoustic source order |
| `collector_gallery.gd` and its GLB | Unaccepted separate collector | Source preserved; hidden only in A/B diagnostic runs |
| `nihei_composition_study.gd`, `concepts.json` | Temporary study-only owner | Never referenced by production scenes; no new physics |

Zones: `chasm_rim` and `descent_gallery`; `red_chamber` is preservation-only. Contracts C0/C1/C2/C3/C5/C6/C8 remain applicable. No new route, gameplay, R4 work, atmosphere change, installation or canonical integration.

Hiding the collector also hides its child practical lamps in A/B. The existing industrial installation lights remain unchanged and no replacement lights are added. The baseline/C comparisons therefore are not claims of identical lighting or pixel appearance; A/B share the same collector-hidden lighting state.

## Verification and unresolved conflicts

- **Preservation PASS:** the historical 1,471 geometry records match exactly. In each A/B runtime, an expanded 1,565-record before/after inventory covering protected R3, fracture, throat and industrial meshes/colliders also has zero changes. Runtime source, shaders, scenes and project settings are unchanged. This does not mean the new proxy envelopes are safe.
- **A fit HOLD:** all three corbel enclosing boxes overlap the lower collar; the north corbel also enters the 2.5 m expanded route envelope. Cylinder-envelope overlap is conservative, not a proven cylinder/triangle collision. Do not admit the corbels as harmless just because the walk passes.
- **B fit HOLD:** 20 proposed members are flagged. Thirteen enter the expanded route envelope. The upper chamber crown includes actual box/triangle overlaps with gallery/deck/guards; upper ties/corbels conflict with the route and fracture region; lower sill members meet the terminal route. Some submerged support flags are water-surface intersections, **not** water-seal failures. Full named records distinguish these cases. Existing supports were not moved to make B fit.
- **Camera PASS, limited scope:** all 18 still transforms, FOV, near and far match across existing, reproduced C, A and B. Native captures are 480×270, Godot 4.7.1 Compatibility, FOV 69. Historical original-camera comparisons are retained separately. Identical fixed-clock setup is used, but no claim of full shader TIME/pixel determinism is made.
- **Movement evidence:** the original production controller walks the selected t≈.735–.85 interval and returns, with route-tangent heading, constant pitch per direction and no hero-targeting glance. Recorded outcomes and per-frame comparisons are in [walk-camera-check.json](walk-camera-check.json). New blocks are noncolliding, so these walks preserve the existing route rather than certify proposed clearance. No full-route or broad technical-closure campaign, performance certification, water sweep, or listening test was run.

Both final walks complete 609 frames / 40.6 seconds with zero airborne ticks and exactly matching production-controller position traces. **Motion-camera equivalence is partial:** A has six eye-orientation mismatches against the existing walk, B has twelve; eye origins, FOV and clip settings match throughout. The affected indices are retained in `walk-camera-check.json` and are not equivalent frame-pair evidence. The controller's existing camera effects were not disabled to force agreement. All 18 fixed still cameras match exactly and remain the direct spatial comparison. No further capture search is authorized.

The fixed historical .75/.78/.81 cameras aim toward C; they are not ordinary forward vision. [Forward comparisons](ordinary-comparison.png), [return views](return-comparison.png), [A motion](A-walk.mp4) and [B motion](B-walk.mp4) expose that distinction. Rim and sixth-landing views remain substantially occluded; lower forward views often look away from the proposed work. No camera was redirected to hide those limitations. Historical C is reproduced with its original visible-facing-only excavation diagnostic and unchanged collision, never treated as a valid cavity.

## Provenance and recovery

Live remote refs were independently verified:

| Branch / state | Exact identity |
|---|---|
| Canonical remote `agent/roadmap-baseline` | `63aa608f9a22f7d206b29caf70f3de867fe94b6e` |
| Browser remote `browser/roadmap-nihei-r4-r6-20261015` | `c7f6fc3f481818babdfdf9180b826ec005dd9e0e` |
| Research remote `codex/r3-nihei-reveal-research` | `e8557f45596292f4ce40ea42655f4cd8b3e6922e` |
| Preserved root `codex/aftermath-hydra-v6-duet` | `a865f1caac1af1bfd30ef087e7b9f1ee9e8b2a03`, dirty |
| Preserved collector `codex/nihei-collector-gallery` | `d2ab015fcf9047a1c5485ebadac3a768d16b2737`, dirty |
| New local study `codex/r3-nihei-composition-study` | Based on `d2ab015fcf9047a1c5485ebadac3a768d16b2737`; final commit in `git-final.json` and chat |
| Local canonical ref, deliberately not advanced | `0c1edd9e0bd76395917418bc0344c327e86a06b2` |

The study uses the actual collector runtime, not the newer documentation-only canonical tree. Browser authority files are archived under `authority/`. No merge or push occurred. Historical subsystem anchors remain Hydra `edaf49e53ec58cf5a746e3cf4e9c0573af537a84`, V1 `bdd75a72df8954cec34034d2e9c0461a76130241`, rejected V2 `ca8bdd31e3ede5fdd1c353a27db517449d53bfe3`, revert `0dab9cda69b08da009775bf1c06cd28a1797250a`, collector prototype `a39d608eaf24227882937dad4b2e7e2c2eed1460`, diagnosis `440a8d30fde0e9746c91620ad085306c4fd81a48`.

Fresh root BAT verifier and bounded rendered `--verify-hydra` probe pass. Embedded installed source is `bdd75a72df8954cec34034d2e9c0461a76130241`; EXE SHA256 is `648c7655ba4bae22f254efb2cd75d8928ddccc3ad32d30ddcacaba8122c98e464`. See [installed probe](installed-probe.txt). The EXE is V1, not this study or the collector candidate. Original root/collector inventories and uncommitted files are audited separately in preservation start/final receipts. Shader-cache write warnings occurred; renderer captures completed. No installation repair was performed.

**Survey error retained:** initial wall contours incorrectly assumed the visible facing retained the hidden throat's regular triangle ordering. Entrance clipping adds triangles, invalidating that assumption. The connection audit exposed it. `repair_composition_survey.py` reconstructs actual sections from triangle intersections, and pressure endpoints now use exact runtime positions. Earlier raw runs and `invalid-survey-*` records are retained and are **not valid final geometry evidence**. The same architectural controls were rebuilt; the only artistic correction was A's opened north wall. Shared-edge float32 rounding uses a documented 1e-4 segment-parameter tolerance only for drawing reconstruction; no production or acceptance-test tolerance changed.

**Capture recovery retained:** a final code audit found `disable_fog=true` on the temporary material. That override was removed. Final evidence uses only `composition-A-protocol-final`, `composition-B-protocol-final`, `composition-A-walk-final` and `composition-B-walk-final`. The preceding survey-corrected images are superseded protocol evidence, not final previews. The preceding B walk stalled at startup with a Jolt job-pool warning and zero frames; its log remains. Only its identified study processes were stopped. Proxy shapes remain flat, shadowless and noncolliding diagnostic masses, with normal fog participation. No production renderer, camera, atmosphere or geometry was changed.

## References, asset gap and next objective

The complete relevant prior packet was reviewed, including diagnosis, design, camera records, source snapshots, rejected siting comparisons and all twelve historical walk contact sheets. Those historical bytes are preserved in the separate research worktree. The retained complete-kit and stain-atlas sourcing gaps remain; the crane and Poly Haven materials are components, not complete architecture.

Freshly inspected [Nant de Drance crane/runway photograph](https://www.nant-de-drance.ch/fileadmin/user_upload/public/Centrale/Caverne_machines_et_Pompe-turbine/01-Pont_roulant.jpg) and [inlet valve photograph](https://www.nant-de-drance.ch/fileadmin/_processed_/c/c/csm_03_01_-Vanne_entree_e56c6e97c5.jpg) inform clear lifting volumes, seated machinery and subordinate human access. [Limmern's operator description](https://www.axpo.com/ch/de/energy/generation-and-distribution/hydropower/limmern-pumped-storage-power-plant.html) informs unequal connected caverns; no fresh Limmern-photo analysis is claimed. Godot 4.7 [SurfaceTool](https://docs.godotengine.org/en/4.7/classes/class_surfacetool.html) and [Camera3D](https://docs.godotengine.org/en/4.7/classes/class_camera3d.html) were checked. No external image is redistributed as an asset; no new dependency, licensed asset, finished machinery or material is admitted.

**Next bounded hero-art objective, conditional on selection and resolved fit:** one main valve court of the chosen structure, including its real rock-bearing support, pressure junction, machine seat, wall thickness and human maintenance/lifting scale. Use authored civil geometry and license-verified components; review that single segment in the same gameplay views. Do not expand across the shaft. Before that work, Jeff must select a direction and the flagged support/circulation conflicts must be resolved in a separately authorized fit revision. This study does not authorize that revision or finished art.

**STOP for Jeff: A, B, or neither.** A choice approves only spatial direction. R3's scoped technical PASS remains intact; its architectural ARTISTIC HOLD and the R4 block remain. Handoff: **Codex / exact model and effort not exposed / SAME CHAT**.
