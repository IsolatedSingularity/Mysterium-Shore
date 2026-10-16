# Performance: HOLD

Godot 4.7.1 Compatibility/Jolt; AMD Radeon 860M, driver reported 25.20.32.03.251128. All profiles: 1280x720 windowed, 480x270 internal, FOV 69, cap 0, VSync 0, intended intensity. Same eight-section controller-input harness; two 5-second visits per section except the two explicitly single-pass diagnostics. No movie encoding or concurrent imports. Existing driver caches retained throughout. Normal-cache means a new process with existing caches, not a pristine driver or OS cache.

| Run | Frames | p50 ms | p95 ms | p99 ms | Max ms | >16.67 | >33.3 | >100 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| baseline-normal | 16594 | 3.982 | 8.798 | 9.833 | 19.456 | 2 | 0 | 0 |
| held-normal | 16230 | 3.985 | 9.366 | 10.278 | 15.779 | 0 | 0 | 0 |
| candidate-normal | 16022 | 4.029 | 9.554 | 10.457 | 16.877 | 1 | 0 | 0 |
| baseline-cache-disabled-valid | 15890 | 4.161 | 9.003 | 10.299 | 555.258 | 23 | 9 | 5 |
| candidate-cache-disabled | 15602 | 4.184 | 9.743 | 10.876 | 170.103 | 16 | 6 | 1 |
| candidate-disabled-repeat | 7906 | 4.1 | 9.537 | 10.509 | 163.006 | 10 | 6 | 1 |
| candidate-disabled-fog-off | 8337 | 3.74 | 9.101 | 10.165 | 166.894 | 10 | 6 | 1 |

Same seeded harness and settings do not make wall-driven weather/physics trajectories identical frame by frame; no exact per-state shader-cost attribution is claimed.

Nearest-rank quantiles. No sampled spikes removed. Full frame rows, per-pass/per-section statistics, section-first-draw versus subsequent interactive rows, and every >33.3 ms row are retained in evidence. Section relocations are diagnostic, not continuous traversal. Startup/world construction and output-file flushes are outside these interactive intervals; startup is reported separately.

| Run | First-pass max | Warm-pass max | Subsequent interactive max |
|---|---:|---:|---:|
| baseline-normal | 19.456 | 14.425 | 19.456 |
| held-normal | 15.779 | 12.652 | 15.779 |
| candidate-normal | 16.877 | 12.448 | 16.877 |
| baseline-cache-disabled-valid | 555.258 | 26.074 | 344.538 |
| candidate-cache-disabled | 170.103 | 27.942 | 68.167 |
| candidate-disabled-repeat | 163.006 | not run | 51.935 |
| candidate-disabled-fog-off | 166.894 | not run | 58.182 |

The candidate red-entry first draw measured 170.103 ms and independently repeated at 163.006 ms. Hiding only CoastalFogVolume after warmup left 166.894 ms. This rejects fog as the sole explanation; that reduced-quality diagnostic is not a candidate or acceptance run. Candidate walking also stalled 68.167 ms in the first cache-disabled pass, and subsequent interactive stalls remained in the repeat. A bad baseline does not excuse these failures.

Godot shader-cache-disabled runs use the retained override.cfg with rendering/shader_compiler/shader_cache/enabled=false, then remove it from the active source by moving it into evidence. No cache was purged. Baseline is a task-owned source snapshot from main 941703f, with its own completed import, using the same external harness. Normal baseline used the installed-equivalent embedded pack. The first snapshot attempt had a missing imported collector-gallery scene and was stopped; its failure log is setup evidence only. The earlier custom-user-directory probe sanitized the absolute path under AppData and was not used for any timing conclusion.

Candidate warmup transaction: normal 724 ms; cache-disabled 3262 ms; repeat 3014 ms; fog-off 3017 ms. These durations exclude world construction and are not process-to-ready latency. Maximum individual two-draw warmup visit: 25.819 / 260.227 / 242.008 / 250.601 ms respectively. The cover remained the startup presentation.

The cache-sensitive first-use pattern is consistent with compilation/upload/driver work, but this instrumentation does not separate those causes. Process and renderer monitors are sampled with possible frame lag and cannot attribute a wall spike independently. No shader simplification, cap, global GPU setting, resolution reduction, or effect removal was applied to the candidate. 60 fps is not certified; 144 fps is not achieved at p95 even in the normal-cache profiles.


## Continuous normal-cache route

Normal spawn, no relocation or physics disabling, coastal road to forest/hill and back, rim/gallery to deep water, dry return, full ascent and road return. Traversal checks passed, 27,604 physics ticks; 64,939 wall frames over 464.4 seconds. p50 6.806, p95 9.700, p99 11.278, max **380.195 ms**; 32 above 16.67, 6 above 33.3, 4 above 100 ms. Every spike is retained. The 183.108/245.303 ms descent and 380.195/114.961 ms ascent spikes were ordinary continuous input, not section relocation. This defeats normal-cache gameplay acceptance despite the short-profile result.

This single route was not repeated or matched against A after the stopping gate failed; no regression magnitude is inferred from it. Boat/water approach remains covered only by the relocated diagnostic, not certified by this continuous road/hill/descent route. The post-result teardown observer error was isolated to the harness and its disconnection added afterward; collected rows end before cleanup. Initial route syntax failure is also retained as test-setup evidence.
