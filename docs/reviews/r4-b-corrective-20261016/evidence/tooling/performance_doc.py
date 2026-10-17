from pathlib import Path
import json
O=Path(__file__).parent;W=O.parents[2];P=W/'docs/reviews/r4-b-corrective-20261016'
d=json.loads((O/'timing-summary.json').read_text())
names=['baseline-target-valid','final-target-normal','baseline-disabled-valid','final-target-disabled','final-disabled-repeat','baseline-continuous','candidate-continuous']
lines=['# Performance: TECHNICAL HOLD','',
'Godot 4.7.1 Compatibility/Jolt, Radeon 860M (driver 25.20.32.03.251128), 1280x720 window, native 480x270, FOV 69, uncapped, VSync off, intended weather. Serial runs, no encoder/import work during timing. Nearest-rank percentiles; every measured frame retained. Existing driver caches were never purged. Godot-cache-disabled tests are diagnostics, not representative clean-driver-cache certification.','',
'The final source meets the sampled normal-cache p95 target but retains reproducible first-use render stalls. Thus 60-fps gameplay robustness is not certified; 144 fps (6.94 ms p95) is not achieved. PASS markers in route logs mean traversal succeeded, not performance acceptance.','',
'| Run | Frames | p50 ms | p95 ms | p99 ms | Max ms | >16.67 | >33.3 | >100 |','|---|---:|---:|---:|---:|---:|---:|---:|---:|']
for name in names:
    s=d[name]['all'];lines.append('| '+name+' | '+' | '.join(str(s[k]) for k in ['n','p50','p95','p99','max','over16_67','over33_3','over100'])+' |')
lines+=['','The continuous candidate is the particle-reuse-only source, saved exactly in evidence/particle-reuse-only.gd. Both continuous routes used the unchanged existing harness and completed 27,604 physics ticks. The final five-view lighting correction was tested with short route windows, startup/state/audio, cancellation and preservation checks; the full continuous sweep was not repeated after that correction. These source boundaries are intentional and must not be collapsed into a claim of a final-source full-route certification.','',
'## Startup and construction','',
'Construction below is synchronous scene instantiation/_ready. Ready includes deferred integrated-gallery construction, any loading warmup and 20 settled spawn frames. They are not subtracted from interactive rows and are not pure process-launch latency. Continuous-route initial `startup` rows are retained separately; they include baseline deferred construction/settling.','',
'| Short run | Synchronous construction ms | Through ready/settle ms | Loading warmup ms |','|---|---:|---:|---:|']
for name in names[:5]:
    info=d[name]['info'];startup=info.get('startup') or {};lines.append(f"| {name} | {info['construction_ms']} | {info['ready_ms']} | {startup.get('duration_ms','none')} |")
lines+=['','| Continuous interactive-only | Frames | p95 ms | p99 ms | Max ms | >16.67 | >33.3 |','|---|---:|---:|---:|---:|---:|---:|']
for name in names[-2:]:
    s=d[name]['interactive'];lines.append('| '+name+' | '+' | '.join(str(s[k]) for k in ['n','p95','p99','max','over16_67','over33_3'])+' |')
lines+=['','## Attribution and stopping evidence','',
'The final cache-disabled lower-entry stall was 60.417 ms (58.910 ms in the draw span), then 56.837 ms (55.918 ms draw span), at the same position (74.85096, -109.81801, 234.19400). Gallery stalls repeated at 39.090/44.073 ms and 36.437/36.421 ms. These are ordinary movement inside the measured windows, not relocation or file output. The first lower-entry draw and dry-return section no longer exceed 33.3 ms in those final candidate diagnostics. This is substantial improvement, not elimination of interactive stalls.','',
'Source inspection showed the frozen loader never enables the acquired beacon and uses the startup sun orientation. A diagnostic hiding only BeaconSurfaceLight removed the lower-entry spike but left 384.264 ms at dry return, rejecting a beacon-only explanation. The bounded correction draws five recorded problem views with the existing acquired light and gameplay sun orientation behind the cover, then restores the two lights. The pre-correction candidate diagnostic max was 363.761 ms. Changes in first-use draw cost support incomplete warmup coverage as a contributor. They do not identify the exact GL driver/compiler/upload call.','',
'The matched main continuous route contains 124.751 ms at (75.63535, -109.5345, 232.7334), near the earlier candidate lower-entry events. Main therefore has an ordinary-play stall too. This does not prove that every prior candidate event, including the old 380 ms dry-return stall, was inherited. The final normal-cache short pair is clean at >33.3 ms, but normal caches have accumulated past test coverage; this is not a first-run guarantee.','',
'Pre-draw/post-draw wall spans include renderer work, synchronization and possible OS scheduling. Process/physics/CPU/GPU monitors are asynchronous, can initially be zero or retain startup values, and must not be summed as same-frame attribution. Observer overhead is logged; snapshot/file output occurs outside measured windows. No GPU power/thermal, native GL call trace, clean driver-cache or subjective real-time motion certification is claimed.','',
'## Retained negative/setup evidence','',
'The first baseline-target and baseline-target-disabled first interval included deferred gallery construction. Those runs are retained, not used as the final controlled pair. The corrected harness waits 20 spawn frames before its windows. Initial candidate-target/disabled and beacon-off diagnostic logs remain in evidence. The final harness only gains clearer metadata wording and explicit visit/cache fields after profiling; evidence/targeted-route-tested.gd preserves the exact timed harness. Early runner metadata labelled candidate-worktree hashes as runtime_hashes even for baseline runs; actual baseline source is identified by the command --path and independently verified 554-file baseline-identity.json. Later runs record actual source-root/harness hashes.','',
'No further runtime correction follows the final repeat. Stage Two, export and installation remain gated.','',
'## Final per-window samples','',
'| Run / visit / section | Frames | p95 ms | p99 ms | Max ms | >33.3 |','|---|---:|---:|---:|---:|---:|']
for name in names[:5]:
    for label,s in d[name]['windows'].items():lines.append('| '+name+' / '+label+' | '+' | '.join(str(s[k]) for k in ['n','p95','p99','max','over33_3'])+' |')
(P/'PERFORMANCE.md').write_text('\n'.join(lines)+'\n')
