# World Design

Mysterium Shore is one finite island developed for density rather than geographic scale. The current road, shore, chasm/descent and impossible lighthouse are the durable identity of the world. Their exact coordinates and local geometry may move as the level matures.

## Design target

The island should feel larger than its footprint because spaces overlap, hide one another and connect vertically. Expansion should primarily come from branches off the existing world: mines, tunnels, buried infrastructure, elevated structures, nearshore spaces and limited underwater exploration. Do not expand the project by adding new islands, planets or disconnected level-select worlds.

The current topology is a strong readable spine with a small number of meaningful branches, loops and secrets. A true open-world or hub structure is not the target for this project. Branches may be short or deep, but they should feel authored and should usually reconnect, reveal a shortcut, provide a new view of a known landmark, or end in a memorable discovery.

The Ratchet & Clank influence is topological only: compact self-contained spaces, memorable landmarks, optional routes and secrets. It does not define tone, combat or mechanics.

## Player experience

Exploration, navigation, atmosphere, architecture and sound are the primary verbs. Horror should come from anticipation, spatial uncertainty, changing context and authored sensory events rather than from filler objectives.

Puzzle-gated progression is not a default design tool. A mine does not need a lock-and-switch puzzle to justify itself. It can justify itself through traversal, discovery, environmental storytelling, sound, threat, scale or a striking spatial reveal.

Secrets should usually reward curiosity with places, views, sounds, routes, encounters or unusual architecture. Do not turn the island into a collectible checklist merely to populate space.

## Spatial grammar

Use these concepts when proposing or reviewing placement:

- **Spine:** the route that keeps the island legible and gives the player a reliable mental reference.
- **Branch:** an optional or secondary route leaving the spine.
- **Loop:** a branch that reconnects to a known space, preferably with a changed view or shortcut.
- **Anchor:** a landmark that helps orientation. The lighthouse, shore, chasm and major road structures are current anchors.
- **Reveal:** a deliberately staged first or changed view of an anchor, space or threat.
- **Secret:** a discoverable space or event whose value is experiential, not merely inventory.
- **Threshold:** a transition where lighting, acoustics, weather, enclosure or traversal language changes enough that the player feels they entered another place.

Before placing a new authored feature, identify which of these roles it serves and how the player discovers it. Avoid arbitrary scatter simply because empty coordinates exist.

## Authorship boundary

Keep continuous mathematical systems procedural where that is already useful: terrain height, sea state, large generated meshes, weather fields and the chasm's continuous geometry.

Prefer declarative scenes/resources/data for game-specific authored concepts that benefit from being inspectable as a unit: rooms, mine sections, structures, encounters, interactive props, secrets, authored sound emitters and reusable set pieces. Do not convert procedural systems to scenes only for ideological consistency.

Exact runtime geometry remains owned by the implementation. `docs/world_layout.json` is the canonical topology/design map for agents and tools, not a replacement physics representation.

## Placement principles

Placement should be justified by player perception. Preserve readable footing and intentional silhouettes. Use occlusion and sightlines to control when landmarks are visible. Repeated props should establish a spatial language rather than appear randomly. Audio emitters should correspond to plausible or intentionally uncanny sources and positions.

New branches need a traversal reason and a sensory identity before they need decoration. Build the broad path, sightlines and acoustic character first; then add detail. A small fully authored route is preferable to a large thin one.

When a feature uses an established engine, rendering, physics or audio technique, research the exact Godot 4.7 behavior and a credible implementation/reference before inventing an approximation. Prototype only when no established technique satisfies the intended effect.

## Growth boundaries

Allowed directions include deeper tunnel networks, mines, additional underground chambers, vertical above-ground spaces, denser interior/exterior connections, nearshore routes and limited underwater exploration.

Not currently in scope: new islands, planet-like level hopping, generic open-world expansion, puzzle chains added to manufacture progression, or large disconnected biomes that dilute the existing island.

The world can become substantially more extensive without becoming geographically much larger.
