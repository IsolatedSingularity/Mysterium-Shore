# Working in Mysterium Shore

Start with `MASTER_CONTEXT.md`. For world design or placement, also read
`docs/WORLD_DESIGN.md` and `docs/world_layout.json`. `README.md` has product,
controls and run commands. Follow a directory README only when working in that area.

- Work toward one primary objective at a time. Order dependent deliverables and
  implement them sequentially. Use parallel agents only when explicitly requested
  and the work is independent.
- Inspect relevant files before editing. Keep changes focused and preserve existing
  behavior unless the objective requires otherwise.
- Classify new work before implementing it. Continuous mathematical systems such as
  terrain, sea state and large generated geometry may remain procedural. Game-specific
  authored concepts such as rooms, structures, interactions, secrets and reusable set
  pieces should usually be inspectable as scenes/resources/data when that improves
  authorship or maintenance.
- Do not guess at established engine, rendering, physics or audio techniques. For
  non-trivial implementations, check the exact Godot 4.7 documentation first and use
  a credible implementation/reference when useful. State the technique and player-
  visible acceptance criterion in the handoff. Prototype by approximation only when
  no established method fits the intended result.
- Use `docs/CONTRACTS.md` to choose regression coverage. Prefer player-facing
  behavior over exact node counts, private fields or incidental implementation shape.
- For substantial visual changes, first audit and present clarifying choices and
  optional suggestions. Wait for the user's direction unless execution is already
  authorized in the current conversation. Do not repeatedly ask for approval.
- When ambiguity materially changes implementation, ask one concise question.
  Otherwise state the assumption and proceed.
- Once authorized, continue through implementation and verification. Evaluate each
  visual piece in its surroundings before moving to the next piece.
- Preserve the island's current identity: coastal road/shore, excavated chasm and
  descent, and impossible lighthouse. Their exact coordinates and local geometry may
  evolve. Expansion should deepen the same island through branches, loops, tunnels,
  vertical spaces or nearshore/underwater areas, not new islands or disconnected
  worlds.
- Preserve the established conifer clusters and forest character unless a change
  explicitly targets them; treat isolated material defects separately from redesign.
- Puzzle-gated progression is not a default design tool. Exploration, traversal,
  atmosphere, architecture, sound and threat should justify spaces first.
- Ask before adding production dependencies, changing public APIs, deleting user
  data, modifying files outside the workspace, or deploying/publishing.
- Delete conclusively obsolete tracked implementation rather than keeping an active
  in-repo museum; Git history is the archive. Do not delete uncertain source assets,
  provenance or user-owned work merely to reduce file count.
- Run relevant tests after code changes. Visual work also needs fresh renderer
  captures; audio needs a recorded mix and a clear distinction between measured
  levels and subjective listening. Never claim an unrun check passed.
- At completion, report changes, verification, remaining uncertainties and the next
  logical task. Leave changes unstaged and uncommitted unless the user requested a
  repository change in the current conversation.
