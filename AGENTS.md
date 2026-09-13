# Working in Mysterium Shore

Start with `MASTER_CONTEXT.md` for targeted reading leads and `README.md` for the
product, controls and run commands. Follow the relevant directory README only
when working in that area. Do not bulk-read assets, `.godot`, `.tools`, or legacy.

- Work toward one primary objective at a time. Order dependent deliverables and
  implement them sequentially. Use parallel agents only when explicitly requested
  and the work is independent.
- Inspect relevant files before editing. Keep changes focused and preserve the
  existing architecture and behavior unless the objective requires otherwise.
- For substantial visual changes, first audit and present clarifying choices and
  optional suggestions. Wait for the user's direction unless execution is already
  authorized in the current conversation. Do not repeatedly ask for approval.
- When ambiguity materially changes implementation, ask one concise question.
  Otherwise state the assumption and proceed.
- Once authorized, continue through implementation and verification. Evaluate each
  visual piece in its surroundings before moving to the next piece.
- Preserve the chasm's overall design and the established forest placement/style.
  Treat isolated material defects separately from redesign requests.
- Ask before adding production dependencies, changing public APIs, deleting user
  data, modifying files outside the workspace, or deploying/publishing.
- Run relevant tests after code changes. Visual work also needs real renderer
  captures; audio needs a recorded mix and a clear distinction between measured
  levels and subjective listening. Never claim an unrun check passed.
- At completion, report changes, verification, remaining uncertainties and the
  next logical task. Leave changes unstaged and uncommitted unless requested.
