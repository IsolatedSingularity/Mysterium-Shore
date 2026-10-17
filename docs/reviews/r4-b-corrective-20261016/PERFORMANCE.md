# Performance: TECHNICAL HOLD

Godot 4.7.1 Compatibility/Jolt, Radeon 860M (driver 25.20.32.03.251128), 1280x720 window, native 480x270, FOV 69, uncapped, VSync off, intended weather. Serial runs, no encoder/import work during timing. Nearest-rank percentiles; every measured frame retained. Existing driver caches were never purged. Godot-cache-disabled tests are diagnostics, not representative clean-driver-cache certification.

The final source meets the sampled normal-cache p95 target but retains reproducible first-use render stalls. Thus 60-fps gameplay robustness is not certified; 144 fps (6.94 ms p95) is not achieved. PASS markers in route logs mean traversal succeeded, not performance acceptance.

| Run | Frames | p50 ms | p95 ms | p99 ms | Max ms | >16.67 | >33.3 | >100 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| baseline-target-valid | 4785 | 6.696 | 9.18 | 10.469 | 22.825 | 3 | 0 | 0 |
| final-target-normal | 4742 | 6.669 | 9.341 | 10.403 | 22.827 | 1 | 0 | 0 |
| baseline-disabled-valid | 2288 | 6.748 | 9.263 | 11.015 | 218.83 | 13 | 8 | 3 |
| final-target-disabled | 2307 | 6.985 | 9.459 | 11.328 | 60.417 | 8 | 3 | 0 |
| final-disabled-repeat | 2353 | 6.664 | 9.428 | 10.839 | 56.837 | 8 | 3 | 0 |
| baseline-continuous | 71225 | 6.326 | 8.446 | 9.538 | 124.751 | 9 | 1 | 1 |
| candidate-continuous | 69772 | 6.321 | 9.052 | 10.249 | 30.919 | 6 | 0 | 0 |

The continuous candidate is the particle-reuse-only source, saved exactly in evidence/particle-reuse-only.gd. Both continuous routes used the unchanged existing harness and completed 27,604 physics ticks. The final five-view lighting correction was tested with short route windows, startup/state/audio, cancellation and preservation checks; the full continuous sweep was not repeated after that correction. These source boundaries are intentional and must not be collapsed into a claim of a final-source full-route certification.

## Startup and construction

Construction below is synchronous scene instantiation/_ready. Ready includes deferred integrated-gallery construction, any loading warmup and 20 settled spawn frames. They are not subtracted from interactive rows and are not pure process-launch latency. Continuous-route initial `startup` rows are retained separately; they include baseline deferred construction/settling.

| Short run | Synchronous construction ms | Through ready/settle ms | Loading warmup ms |
|---|---:|---:|---:|
| baseline-target-valid | 5496.847 | 6136.757 | none |
| final-target-normal | 5844.448 | 7087.514 | 822 |
| baseline-disabled-valid | 5776.067 | 8304.722 | none |
| final-target-disabled | 5597.125 | 9716.018 | 3577 |
| final-disabled-repeat | 5914.477 | 9976.579 | 3537 |

| Continuous interactive-only | Frames | p95 ms | p99 ms | Max ms | >16.67 | >33.3 |
|---|---:|---:|---:|---:|---:|---:|
| baseline-continuous | 71192 | 8.445 | 9.528 | 124.751 | 3 | 1 |
| candidate-continuous | 69723 | 9.05 | 10.247 | 30.919 | 4 | 0 |

## Attribution and stopping evidence

The final cache-disabled lower-entry stall was 60.417 ms (58.910 ms in the draw span), then 56.837 ms (55.918 ms draw span), at the same position (74.85096, -109.81801, 234.19400). Gallery stalls repeated at 39.090/44.073 ms and 36.437/36.421 ms. These are ordinary movement inside the measured windows, not relocation or file output. The first lower-entry draw and dry-return section no longer exceed 33.3 ms in those final candidate diagnostics. This is substantial improvement, not elimination of interactive stalls.

Source inspection showed the frozen loader never enables the acquired beacon and uses the startup sun orientation. A diagnostic hiding only BeaconSurfaceLight removed the lower-entry spike but left 384.264 ms at dry return, rejecting a beacon-only explanation. The bounded correction draws five recorded problem views with the existing acquired light and gameplay sun orientation behind the cover, then restores the two lights. The pre-correction candidate diagnostic max was 363.761 ms. Changes in first-use draw cost support incomplete warmup coverage as a contributor. They do not identify the exact GL driver/compiler/upload call.

The matched main continuous route contains 124.751 ms at (75.63535, -109.5345, 232.7334), near the earlier candidate lower-entry events. Main therefore has an ordinary-play stall too. This does not prove that every prior candidate event, including the old 380 ms dry-return stall, was inherited. The final normal-cache short pair is clean at >33.3 ms, but normal caches have accumulated past test coverage; this is not a first-run guarantee.

Pre-draw/post-draw wall spans include renderer work, synchronization and possible OS scheduling. Process/physics/CPU/GPU monitors are asynchronous, can initially be zero or retain startup values, and must not be summed as same-frame attribution. Observer overhead is logged; snapshot/file output occurs outside measured windows. No GPU power/thermal, native GL call trace, clean driver-cache or subjective real-time motion certification is claimed.

## Retained negative/setup evidence

The first baseline-target and baseline-target-disabled first interval included deferred gallery construction. Those runs are retained, not used as the final controlled pair. The corrected harness waits 20 spawn frames before its windows. Initial candidate-target/disabled and beacon-off diagnostic logs remain in evidence. The final harness only gains clearer metadata wording and explicit visit/cache fields after profiling; evidence/targeted-route-tested.gd preserves the exact timed harness. Early runner metadata labelled candidate-worktree hashes as runtime_hashes even for baseline runs; actual baseline source is identified by the command --path and independently verified 554-file baseline-identity.json. Later runs record actual source-root/harness hashes.

No further runtime correction follows the final repeat. Stage Two, export and installation remain gated.

## Final per-window samples

| Run / visit / section | Frames | p95 ms | p99 ms | Max ms | >33.3 |
|---|---:|---:|---:|---:|---:|
| baseline-target-valid / 0/lower-entry | 961 | 6.864 | 7.314 | 18.06 | 0 |
| baseline-target-valid / 0/gallery-bottom | 340 | 10.188 | 12.353 | 22.825 | 0 |
| baseline-target-valid / 0/dry-return | 1076 | 9.528 | 10.673 | 12.097 | 0 |
| baseline-target-valid / 1/lower-entry | 978 | 6.686 | 7.221 | 7.752 | 0 |
| baseline-target-valid / 1/gallery-bottom | 340 | 10.094 | 12.16 | 12.366 | 0 |
| baseline-target-valid / 1/dry-return | 1090 | 9.305 | 10.304 | 10.961 | 0 |
| final-target-normal / 0/lower-entry | 971 | 6.796 | 7.375 | 8.038 | 0 |
| final-target-normal / 0/gallery-bottom | 339 | 9.807 | 12.227 | 13.349 | 0 |
| final-target-normal / 0/dry-return | 1075 | 9.518 | 10.467 | 22.827 | 0 |
| final-target-normal / 1/lower-entry | 960 | 6.745 | 7.353 | 8.12 | 0 |
| final-target-normal / 1/gallery-bottom | 331 | 10.04 | 12.253 | 12.739 | 0 |
| final-target-normal / 1/dry-return | 1066 | 9.536 | 10.426 | 10.996 | 0 |
| baseline-disabled-valid / 0/lower-entry | 902 | 6.782 | 7.514 | 218.83 | 4 |
| baseline-disabled-valid / 0/gallery-bottom | 318 | 10.157 | 18.405 | 217.606 | 2 |
| baseline-disabled-valid / 0/dry-return | 1068 | 9.506 | 10.462 | 79.332 | 2 |
| final-target-disabled / 0/lower-entry | 921 | 7.108 | 7.972 | 60.417 | 1 |
| final-target-disabled / 0/gallery-bottom | 324 | 10.926 | 28.347 | 39.09 | 2 |
| final-target-disabled / 0/dry-return | 1062 | 9.599 | 10.76 | 19.151 | 0 |
| final-disabled-repeat / 0/lower-entry | 956 | 6.789 | 7.974 | 56.837 | 1 |
| final-disabled-repeat / 0/gallery-bottom | 329 | 10.443 | 23.061 | 44.073 | 2 |
| final-disabled-repeat / 0/dry-return | 1068 | 9.745 | 10.602 | 22.872 | 0 |
