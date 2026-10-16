# World Design

Mysterium Shore is one finite island developed for density, verticality and sensory depth rather than geographic sprawl. The road/shore, hill branch, excavated chasm/descent, red chamber and impossible offshore lighthouse are the durable identity of the world. Exact coordinates and local geometry may evolve.

## Topology

The island uses a readable spine with meaningful branches, loops, vertical spaces and secrets. A true open world is not the target for this project.

Current grammar:
- **Spine:** the coastal road and chasm approach that keeps orientation legible.
- **Branch:** an optional route such as the shore/boat excursion or hill witness trail.
- **Loop:** a secondary route that reconnects to known space, ideally with a changed view or shortcut.
- **Anchor:** a landmark used for orientation, currently dominated by the lighthouse, shore, hill and chasm.
- **Threshold:** a transition in enclosure, acoustics, weather, lighting or traversal language.
- **Reveal:** a deliberately staged new view of a place, object or threat.
- **Secret:** a discovery whose reward can be experiential rather than inventory.

Future density should come from mines, tunnels, buried infrastructure, elevated/interior spaces, nearshore routes and limited underwater exploration. No new islands or planet-like disconnected worlds.

A future lighthouse interior is compatible with this rule. It may use a near-origin interior representation or loading transition while remaining fictionally the same lighthouse on the same island.

## Experience priorities

**User-approved thematic connection, 2026-10-15:** imply a single
machine–flesh–lighthouse phenomenon through physical and architectural
details, uncanny organ discoveries, sonic responses, weather and progression.
Avoid overtly explaining the connection. The object is cohesive and
escalating dread, not a museum of disconnected monster props. Keep visual
restraint, quiet stretches and uncertainty.

The current R4–R6 research sprint emphasizes whole-island atmosphere,
the forest ascent and anatomy/interactions/UI, then premium targeted audio.
The R3 Nihei shaft artistic gate must be accepted before R4 implementation;
this is not permission to relocate protected stair structure.


Exploration, navigation, architecture, atmosphere, sound and threat are the primary tools. Puzzles are not a default progression system. A mine does not need a lock-and-switch puzzle to justify itself; traversal, uncertainty, sound, threat, scale and discovery can carry the experience.

Secrets should usually reveal places, sounds, views, encounters, routes or architecture. Do not turn the island into a checklist of collectibles merely to populate space.

## Scale vocabulary

Do not translate adjectives such as “huge”, “tiny” or “megalophobic” into one arbitrary uniform scale multiplier.

Treat these dimensions independently:
- axial/height scale,
- radial/thickness scale,
- distance,
- head/crown scale,
- detail scale,
- apparent screen occupancy from named reference cameras.

Useful qualitative classes are **human**, **architectural**, **monumental** and **megalophobic**. A megalophobic object is not merely a tall building. It should overwhelm normal human scale and may dominate a substantial fraction of the frame in an approved view.

For important scale work, first produce reference captures and get human approval. Those approved frames become the visual contract. Preserve the relationship rather than blindly preserving one metre value.

### Lighthouse-specific rule

The lighthouse is an impossible observer, not a uniformly scaled cylinder.

- Height and thickness are independent.
- The lantern/crown is a rigid head with its own articulation.
- An explicit optical point behaves as the eyes.
- Turning toward the player must not squash, shear or shrink the lantern.
- The finale is allowed to be visually enormous. A beam or lantern occupying much of the sky can be correct when intentionally staged.
- Scaled-space/camera-relative rendering is an implementation technique, not the fiction's physical scale.

## Authorship boundary

Keep continuous mathematical systems procedural where useful: terrain, sea state, chasm cross-sections, weather fields and large generated surfaces.

Prefer scenes/resources/data or focused builders for authored concepts that benefit from inspection as a unit: rooms, mine sections, structures, encounters, secrets, sound emitters and reusable set pieces.

Do not convert procedural systems to authored scenes only for ideological consistency, and do not generate recognizable ordinary objects from primitives when a better licensed asset is readily available.

## Asset-first rule

For a recognizable ordinary asset or humanoid:
1. Search reputable CC0 or otherwise project-compatible sources.
2. Verify license and source before use.
3. Prefer a suitable existing mesh/rig over a crude procedural approximation.
4. Apply Mysterium's materials, scale and presentation treatment to establish cohesion.
5. Record provenance with the admitted asset.

Procedural construction remains appropriate for impossible architecture, geological forms, abstract relics and intentionally alien bodies.

## Placement

Before placing a major authored feature, identify its role in the topology and how the player discovers it. Use sightlines, occlusion, sound and landmarks deliberately. Repeated props should establish spatial language rather than fill empty coordinates.

Build broad route, silhouette, reveal and acoustic identity before decorative detail. A small fully authored branch is preferable to a large thin one.

## Encounters

The forest witness is initially an encounter, not a conventional enemy. Its first procedural-animation phase should use delayed, constrained, unsettling corrections and unseen repositioning. Full locomotion/chase is a later phase after the rig and motion language are accepted.

When locomotion arrives, it should be designed for specific authored routes and terrain rather than treated as a generic open-world NPC.

## Technical research rule

When implementing an established engine/rendering/physics/audio technique, inspect the exact Godot 4.7 documentation and at least one credible implementation/reference where useful. Do not substitute an invented approximation simply because it is easier for an agent to generate.
