# R4/R5/R11: a coastal site, not a scatter field

2026-10-15. Research proposal; no forest redesign, route edit or asset admission. Preserve the existing island silhouette, liked timber language, witness encounter, accepted chasm and camera treatment. Owners: `src/world/ground_surface.gd`, `terrain_builder.gd`, `hill_route.gd`, `prop_field.gd`, `forest_witness.gd`; weather/audio ownership remains separate. Read the [R5 dossier](../r4-r6-20261015/R5_ASCENT_ITEMS_UI.md) before using this extension.

## Choose a reference ecology without secretly choosing a new art direction

Olympic coastal forest is a useful **analog** for a wet, exposed conifer coast, not a declaration that Mysterium is in Washington or must replace its trees with a botanical inventory. The National Park Service's [coastal forest account](https://www.nps.gov/olym/learn/nature/coastal-forest.htm) describes tall conifers, head-high shrubs, fern/moss ground layers, wet openings, and wind-flagged coastal trees. It also explains that much driftwood arrives through river delivery, rather than every log simply falling from the immediately adjacent slope. The [temperate rainforest account](https://home.nps.gov/olym/learn/nature/temperate-rain-forests.htm) describes epiphytes, nurse logs and roots left suspended after their supporting wood decays.

These mechanisms explain visible differences across a site. They do not justify applying moss to every face, clustering every tree identically, or putting decorative roots across the walking line. North and colleagues' [forest-structure comparison](https://research.fs.usda.gov/treesearch/24983) is particularly useful corrective evidence: old forests with different disturbance and canopy regimes show different spacing, gaps and understory conditions. There is no universal 'natural forest = Poisson clusters' rule.

## Proposed site model

Before placement, inspect the actual height surface and a short route walk. Mark a small number of environmental patches, keeping these as authored design data rather than a new runtime ecological simulator:

| Patch | Causal interpretation | Observable requirements |
| --- | --- | --- |
| Exposed seaward edge/ridge | Wind and salt exposure, shallow or disturbed substrate | Unequal crowns, more open sky, directional branch silhouettes; do not use identical uniformly scaled trees. |
| Sheltered mature interior | Canopy shade, accumulated litter and woody debris | Distinct canopy/understory layers; broad dark intervals; larger trunks interrupted by occasional gaps rather than a hedge wall. |
| Wet hollow/drainage crossing | Local water accumulation and flow | Moss/fern or other selected wet-ground grouping, darker substrate, water exit and elevated local walkway only where justified. |
| Gap or disturbed edge | Fallen tree, cut, maintenance or changed light | A locally different size/age mix; visible cause such as a stump/root plate, not random sparse density. |
| Maintained route margin | Repeated access, pruning, drainage clearance | A coherent walking corridor, occasional cut ends and repairs; understory does not uniformly penetrate railings or treads. |

This is a compositional proposal, not a species-distribution prediction. Record which existing forms already supply each layer. Establish missing principal tree silhouettes before purchasing detail with dozens of tiny plants. Keep enough negative space that the witness can be glimpsed as a figure, rather than making every encounter depend on fog or a forced look.

Placement should be conditional on terrain normal, substrate, exposure and neighborhood. A tree needs a credible root/ground intersection. A fallen trunk needs a supported or deliberately suspended pose. A fern grouping needs a locally plausible floor. Share a low-frequency wind direction between rain and vegetation; vary local compliance by branch/plant size rather than giving every leaf unrelated world-space noise. Preserve still intervals and do not alter the accepted lighthouse/Hydra motion to match vegetation.

A practical offline sequence is: survey terrain and preserve masks; author environmental patches; place a few major trunks/deadwood forms; inspect route cameras; add understory in selected patches; resolve root/soil interfaces; only then add bounded litter and wind. Seeded placement is useful for reproducibility, not evidence of realism. Prefer existing placement infrastructure to a new biome framework.

## Path construction and maintenance history

The [US Forest Service Trail Construction and Maintenance Notebook](https://www.fs.usda.gov/t-d/pubs/htmlpubs/htm07232806/toc.htm), particularly [tread construction](https://www.fs.usda.gov/t-d/pubs/htmlpubs/htm07232806/page08.htm), is a practical construction reference. The indexed text discusses durable bench construction and drainage. Direct retrieval of the tread page was blocked during this pass, so no unseen diagram or precise dimensional standard is claimed. Real-trail drainage guidance is not a mandate to change this game's approved tread widths, risers or collision.

For the first future R5 switchback, ask four concrete questions. Where is the walking surface supported? Where does water entering from uphill leave? How would a worker replace a board or reach the next landing? What visible trace remains where maintenance stopped? A credible answer changes the layout, not merely its texture.

Use a low route that follows a plausible contour where possible. A landing should fit a useful turn and connect load into real terrain or an explicit framed span. Retain the liked boards/stringers/posts; do not solve the rigid diagonal layout by inventing a completely different stair kit. Add continuous usable guards on exposed sides without turning the path into an arbitrary fence maze. A necessary wet-ground crossing can be a short raised section; making the entire climb a floating trestle needs a site reason and visible foundations.

Drainage is a connected path, not a puddle decal. Show uphill interception or board gaps, a low outlet, and downstream erosion/deposition consistent with that outlet. Avoid a culvert ending in intact earth, or rain entering a roofed space without an opening. Use restrained repair differences: replaced planks, worn contact edges, cleaned channels beside clogged abandoned ones. Cut wood should have a coherent grain/end-grain direction; stretch-free board materials and contact shadows matter more than randomized plank colors.

Physics and appearance have different jobs. Preserve smooth hidden support for the player. Visible treads and supports must nevertheless meet it closely enough not to imply floating feet or a walkway detached from the slope. Never replace the accepted movement collision with hundreds of tiny detailed collision pieces simply because the rendered staircase is more detailed. The [physics dossier](R7_RENDERING_PHYSICS.md) explains why seam fixes require real capsule evidence, not just point rays.

## Coast, wetness and weather coupling

Treat the coast as adjacent material zones with causes: exposed rock, deposition, wet margin, drainage mouth and vegetation setback. Do not introduce a new erosion or wave simulation merely to obtain these zones. Sample the existing terrain and sea state. Preserve shoreline/swimming access and the wave clocks used by boat/player physics.

R4 wetness should distinguish transient surface water from longer-lived saturation and staining. The proposal is a small shared exposure/wetness input consumed by material and audio owners, not competing timers in every shader. Exposed horizontal surfaces can accumulate water; sheltered undersides should not acquire the same gloss. Rust/leak paths start at plausible joints or sources and follow gravity. Moss, abrasion and water films should not all have the same noise mask or response time. Retain dark depth and material identity instead of adding uniform shiny highlights.

At 480x270, the useful image structure is canopy mass, trunk rhythm, route edge, wet/dry patches and a few readable foreground surfaces. Thin alpha foliage and high-frequency gloss can shimmer during ordinary walking even when a still looks detailed. Use a native-resolution movement test before multiplying instances. LOD and material simplification must preserve the local silhouette; a single giant MultiMesh is not a promise of individual-instance culling. Consult [Godot MultiMesh optimization](https://docs.godotengine.org/en/4.7/tutorials/performance/using_multimesh.html) when implementing spatial batches.

## Assets and first proof

The [asset register](ASSETS_EVIDENCE.md) prioritizes principal trees and coherent supporting layers, not just accessories. Poly Haven's Pine Forest collection is a potentially coherent source family. Its Pine Tree 01 page advertises a very large source mesh, so 'free' does not mean suitable for immediate instancing. Inspect supplied variants and author a reviewed LOD if needed. Do not assume every listed tree is the right species or silhouette for the accepted scene.

**Future sample:** one existing switchback and its immediate approach/return context. PRESERVE the route endpoints, accepted tree skyline and witness semantics; MODIFY local route fit, necessary support/drainage and the smallest contextual planting correction. FORBID global forest replacement, new foliage/terrain dependencies, broad regrading, lighting/fog camouflage, and R3 stair changes. Provide a terrain section, simple runoff/support annotations and matched real-game approach, turn, side and return views plus a walk. These annotations explain the design; they are not renderer evidence.

Minimum checks are import/startup, two-way capsule traversal, edge/turn clearance, blocked-input footsteps, terrain contact and no accidental encounter regression. Judge the result in ordinary rain and shelter, then stop after one bounded correction. Broader performance and route coverage follow acceptance. Reject the sample if it still reads as a repeated floating diagonal with decorative plants, even when every route check passes.
