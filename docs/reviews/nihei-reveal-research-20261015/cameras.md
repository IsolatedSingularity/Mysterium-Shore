# Fixed and proposed gameplay camera contract

All coordinates are world metres. Camera basis columns X/Y/Z and origin O are copied exactly in [cameras.json](cameras.json); Godot looks along -Z. FOV 69 degrees, near 0.16 m, far 240000 m, 480x270 Compatibility. No camera was changed or new capture generated in this pass.

| View | Eye XYZ | Basis source / role |
|---|---|---|
| 01-shaft-rim.png | 3.362394, -0.213000, 145.280487 | `fixed` record, exact historical basis; regression or C approach |
| 02-r3-landing.png | 0.222382, -40.485001, 266.786102 | `fixed` record, exact historical basis; regression or C approach |
| 03-lower-stair.png | 21.325094, -85.045006, 111.847580 | `fixed` record, exact historical basis; regression or C approach |
| 04-cross-shaft.png | -80.011665, -64.365005, 175.590408 | `fixed` record, exact historical basis; regression or C approach |
| approach-0.750.png | 6.864450, -82.485001, 108.778893 | `fixed` record, exact historical basis; regression or C approach |
| approach-0.780.png | 28.297457, -86.325005, 114.189468 | `fixed` record, exact historical basis; regression or C approach |
| approach-0.810.png | 47.979794, -89.485001, 123.948418 | `fixed` record, exact historical basis; regression or C approach |
| approach-0.840.png | 65.172218, -93.005005, 137.811142 | `fixed` record, exact historical basis; regression or C approach |
| A-tangent-sixth t=0.37 | 0.217198, -40.485001, 265.136108 | `sites` record; failed-site context, not construction target |
| B-late-north t=0.73 | -8.015393, -80.925003, 108.264969 | `sites` record; failed-site context, not construction target |
| C-late-east t=0.81 | 47.979794, -89.485001, 123.948418 | `sites` record; failed-site context, not construction target |

The original `02-r3-landing` is the outer-lane sixth landing aimed at the old collector. `A-tangent-sixth t=.37` is a separate center-route camera aimed at trial A. Preserve both labels; they are not interchangeable. The old `04-cross-shaft` is the across-central-void regression view. Retain its existing aim even if the proposed hero is off-center.

Primary planned reveal views are the unchanged C-oriented .78 and .81 transforms, preceded by .75 and followed by .84. Supplementary forward-up and backward-up standing views use the .81 eye and an explicitly specified 18-degree elevation with route-tangent heading (nearest route index 519). Their numerical basis is in `proposed_additional`. They have never been rendered and must not be labelled historical evidence.

## Walking protocol and missing evidence

Reuse the retained `collector_gallery_siting_walk.gd` protocol: stage at route t=.765 plus 0.85 m, settle 30 physics ticks, ordinary forward input, index 493 toward 526, fixed simulation 60 Hz, capture every fourth tick (15 fps). Its existing one-off glance at index 515 ramps yaw by -20 degrees and `_camera_pitch` from -10 to 18 over 180 ticks. Preserve this exact scripted comparison and also record an ordinary unforced forward/backward walk for artistic review. Do not add extra glances to make the candidate pass.

The historical clip contains only the outbound frames, 188 total / 12.533333 s. The manifest records an unfilmed return. Capture the return as a new explicitly labelled sequence at the same production-controller settings; record actual camera bases/times rather than manufacturing them from standing transforms. Same eye positions cannot guarantee matched bob, weather or shader TIME. The existing last 19 outbound comparison frames have unequal camera bases.

Preserve all historical bytes. Future capture folders must be unique and retain before/after source hashes, renderer/engine, viewport, seed 711, actual simulation/ritual/water/weather clocks and per-frame camera data. Targeting a different structure, changing FOV or freezing a different state makes evidence non-comparable. No full-route runtime QA or fresh installation test was performed here.
