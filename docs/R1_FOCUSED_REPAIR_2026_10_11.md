# R1 focused technical repair: PASS

R1 technical findings are resolved. The user's approved heavy taper and 0.80
dithering remain frozen; motion remains provisionally accepted and unchanged.
R2 is authorized for a later architecture chat, **not open or implemented**.
The user explicitly permits a documented 144 fps stretch miss as nonblocking
when the 60 fps minimum and applicable R1 contracts pass. This is the disposition
used here; neither C9 threshold was changed.

Admission verified local/remote `codex/r1-technical-close` at
`5e5f0321607de8f5b916a0463115c2ae336e2f70`, canonical at
`6cd7be2819d70d71cb41b259d3d5b328e9b539ab`, and approved candidate at
`caa10e0be8c306ff9ae781afbc6d9074b20f2a8c`. All ancestry is linear. The repair
implementation and fresh capture source is
`f68800d16c2a9ae07200802d21348a33e5cec4b4`. The final closure commit includes this
report and evidence; canonical integration is an ordinary fast-forward to that
commit after fresh remote verification. The approved candidate stays at caa10e0.

## Exact repairs

Only `src/world/lighthouse_system.gd` changed in production:

1. **Head-local transform precision.** For neck transform `(R,n)` and head
   `(H,h)`, local translation is `inverse(R) * (h-n)`. The previous affine
   inverse composition evaluated two large rotated origins before subtracting
   them, losing float32 bits. The repair subtracts nearby origins first, while
   retaining the same inverse basis and mathematical transform. No endpoint
   nudge, new attachment, root-position change or pose change. A four-form probe
   over all 2,525 cases measured old 0.00342789967544 m, relative-head-only
   0.00293286470696 m, relative-root-only 0.00293809943832 m, and both
   0.00293286470696 m. Only the head-local change was needed and retained.
   See the [Godot affine transform reference](https://docs.godotengine.org/en/latest/classes/class_transform3d.html#class-transform3d-method-affine-inverse)
   for API semantics; numeric evidence uses the actual 4.7.1 binary, not an
   assumption about documentation version or double-precision vectors.
2. **Foundation normals.** Exact Vector2 dictionary keys compared independently
   rounded positions: profile radii pass through packed float32 vectors whereas
   the first drum uses its direct radius expression. The fixed 32-sector open
   ring emits `(a,c,b), (b,c,d)`. Correspondence now follows those angular sample
   indices, with topology/height assertions and a distinct closing TAU sample.
   No arbitrary rounding tolerance, skipped vertices, radius or vertex edits.
3. **Bearing validation.** An independent planar `atan2`/`lerp_angle` reference
   checks the rest-to-live bearing using max(acquisition, eased pressure) across
   all 2,525 poses and the named road/rim/deep locations. It replaces the obsolete
   equality between partial and full awareness. Existing continuity, player
   response, full-pressure live bearing, gross gaze and fine optical checks stay.
   Production awareness/animation code is untouched.

The heavy-taper test's bitwise global optical equality also necessarily retained
the old rounding error. It now requires exact local attachment semantics and
keeps its existing independent ideal-versus-rendered 3 mm gate. Every existing
tight geometry, pose, placement, seat and normal bound remains unchanged.

## Verification and preservation

Compact tracked evidence: [reviews/r1-focused-repair](reviews/r1-focused-repair/).
Raw uniquely named runs: `artifacts/qa/r1-repair-20261011/`. Receipts preserve
commands, source commits, dirty status and source hash. Original failed outputs
remain intact. Early parser inference failure was corrected with an explicit
integer type; the historical bitwise-optics test failure is retained alongside
its justified replacement and passing result.

| Check | Result |
| --- | --- |
| Strict broader rig | PASS, 2,525 poses; max optical 0.00293286470696 m < 0.003 m |
| Independent precision/default preservation | PASS, same full domain; all 23 default mesh surface arrays byte-identical to 5e5f032; every authored head/neck/spine pose and approach offset exactly equal |
| Actual beam source | Max 0.00102313561365 m < 0.003 m; pivot/WatchOrigin error 0; minimum acquired aim dot 0.99999988079071 |
| Default and seven independent controls | All build; default joint gap 0; body-radius 1.05 gap 0.001953125 nominal units, below unchanged 0.02 bound; max normal error < 0.0001 |
| Rest awareness | 29,524 checks PASS; max attachment 0.00195788755082 m |
| Heavy taper | 23,830 checks PASS; joint gap 0; max normal error 0.0000987636; max attachment 0.00120225315914 m |
| Real Compatibility renderer | 12 references and all 24 CPU/GPU projection probes PASS |
| Matched still capture | Four matching camera/state records; all eight interleaved repeat pairs identical |
| Static/Python/baseline metadata | 8 static checks; 77 Python tests with two skips; immutable v1 record validates |

The off-default positional gap comes from the existing vertex generation, which
was not changed; the repair changes only the normal assignment. All default
arrays, including normals and indices, are exactly preserved. No claim is made
that off-default independent geometry is newly artistically approved.

The earlier closure's ordinary-input ritual, four cancellations, live tracking,
reset/aftermath, beam-volume and temporal evidence remains applicable: no input,
state, motion or shader logic changed. Those long suites were not repeated.
Exact engine/renderer/Jolt identity is reconfirmed in the fresh capture manifest.

## Approved visual comparison

The immutable baseline remains
`docs/visual_baselines/r1-heavy-080-approved-20261011/record.json`.
Fresh clean-source capture is `artifacts/qa/r1-dither/repair-final-20261011/`;
[matched pairs](reviews/r1-focused-repair/matched-visuals.png) and
[renderer references](reviews/r1-focused-repair/render-contact.png) were inspected
at native scale. Three images are pixel-identical. In the red chamber only pixel
(82,154) changes from RGB (19,0,0) to (13,0,0), one of 129,600 pixels. Cameras,
simulation state, clocks, uniforms and 30-frame settling match. No material
presentation change was observed; this is preservation of the user's acceptance,
not a new artistic approval. The original baseline and manifests are unmodified.

## Bounded road diagnosis

Ryzen AI 7 350 / Radeon 860M, driver 32.0.22032.3003. Godot 4.7.1,
Compatibility/OpenGL3/Jolt, internal 480x270, actual fullscreen 1920x1200,
existing VSync off, no fixed FPS. Four serial runs used the same night-road
configuration, 240 warmup and 1,440 measured frames. Diagnostic flags affect
only their named run; shipping settings were never changed.

| Run | Avg ms | p95 ms | Max ms | Draw calls | Objects | 60 minimum | 144 stretch |
| --- | ---: | ---: | ---: | ---: | ---: | --- | --- |
| Normal repeat | 5.46 | 7.15 | 9.48 | 977 | 744 | PASS | MISS |
| Normal with timing observer | 5.72 | 7.51 | 17.12 | 960 | 727 | PASS | MISS |
| No shadows, timing observer | 6.93 | 9.18 | 23.17 | 711 | 657 | PASS | MISS |
| Low rain, timing observer | 8.88 | 11.48 | 15.39 | 978 | 745 | PASS | MISS |

Viewport render CPU/GPU p95 respectively: normal 3.012/5.848 ms, no shadows
3.915/7.477 ms, low rain 3.716/9.334 ms. Process/physics monitor p95 were
15.965/2.057, 22.018/2.707 and 14.245/2.459 ms. These cached monitor snapshots
are lagged/overlapping indicators, not additive per-frame timing components.
Full averages/maxima are retained in logs. Wall-clock PERF measurements govern
the gate. The observer itself adds work; its result is not substituted for the
plain normal repeat.

The stretch miss repeats, but the original 9.39 ms is not a stable fixed cost.
Lower draw calls did not monotonically improve GPU or wall time. GPU time is a
substantial contributor and rises across the diagnostic sequence; CPU spikes
and run-to-run variation also exist. This does not isolate shadows or rain as
a repairable bottleneck. Power/thermal/scheduling causes were not separately
measured and cannot be distinguished conclusively by this small matrix.
Other local chats were active in unrelated workspaces; shared-machine load was
not controlled. Godot benchmark instances themselves ran strictly serially.
The same nonfatal shader-cache warning appears in every run; it does not prove
the cause of the timing variation. No cold-cache campaign, repeated sweeps,
quality reduction or speculative optimization was justified.

There is no demonstrated blocking regression: normal p95 remains below 16.67 ms
and below the prior road sample, rendering workload/default mesh data are
unchanged, and even the diagnostic runs meet 60 fps. This is not a claimed
performance improvement or exhaustive performance proof. The 144 fps road
shortfall is **explicit nonblocking stretch debt**, as authorized in this request.
The five other previously measured scenes remain recorded at p95 3.64–6.10 ms;
they were not rerun or represented as fresh measurements.

## Change inventory and handoff

Production: `src/world/lighthouse_system.gd` only, the two repairs above.
Tests: `test_horror_direction.gd`, `test_lighthouse_heavy_taper.gd`, new
`test_lighthouse_precision.gd`, new QA-only `road_profile.gd`.
Tooling: `tools/qa/r1_closure.py` adds the exact historical repair baseline and
dirty/source-hash receipts. Other changes are documentation/status and evidence.
No shader, geometry defaults, material, motion, camera or game-settings change.

All 12 recorded user-owned untracked files were hash-preserved. One Shore
worktree; no Test folder, copied game, destructive reset, rebase or force-push.
The closure branch is pushed before canonical's safe normal fast-forward.

**R1 PASS; R2 authorized, NOT OPEN.** Next: **Codex / Astra High / NEW CHAT** for
R2 wall-to-wall chasm-water architecture. This pass used the requested **Codex /
Astra Medium / SAME CHAT** workflow; actual model selection is not independently
exposed. Beam cosmetics and bespoke lighthouse sound remain deferred until
after R2. Attachment and aim passed here. Advanced HRTF remains R8.
