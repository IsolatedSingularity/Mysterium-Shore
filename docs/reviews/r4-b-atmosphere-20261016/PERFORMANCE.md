# R4-B measured traversal

Milliseconds, nearest-rank percentiles. Pass 0 = first traversal in that process; pass 1 = repeat.
Normal controller input; explicit relocation between sections. No encoding during measurements.
Driver cache retained throughout. Only candidate-cache-disabled disables Godot disk shader cache.
This is not a clean-driver-cache experiment. CPU/GPU monitor samples are asynchronous and do not sum to wall time.

| Run/pass/section | frames | median | p95 | p99 | max | >16.67 | >33.33 | draw p50 | CPU/GPU render p50 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| installed-native-01/0/walking | 651 | 7.56 | 10.54 | 12.16 | 23.45 | 4 | 0 | 1116 | 2.49/7.43 |
| installed-native-01/0/shore-swim | 1294 | 3.80 | 4.69 | 5.34 | 41.18 | 1 | 1 | 544 | 1.25/3.65 |
| installed-native-01/0/boat | 2524 | 1.94 | 2.92 | 3.69 | 5.62 | 0 | 0 | 173 | 0.70/1.83 |
| installed-native-01/0/red-entry | 566 | 8.77 | 9.78 | 11.29 | 34.99 | 1 | 1 | 655 | 1.80/8.55 |
| installed-native-01/1/walking | 644 | 7.65 | 10.70 | 11.95 | 13.69 | 0 | 0 | 1124 | 2.76/7.51 |
| installed-native-01/1/shore-swim | 1285 | 3.85 | 4.74 | 5.48 | 10.29 | 0 | 0 | 545 | 1.27/3.68 |
| installed-native-01/1/boat | 2781 | 1.68 | 2.65 | 3.08 | 7.14 | 0 | 0 | 179 | 0.67/1.54 |
| installed-native-01/1/red-entry | 560 | 8.89 | 9.93 | 11.37 | 12.50 | 0 | 0 | 651 | 1.82/8.75 |
| source-first/0/walking | 643 | 7.63 | 10.41 | 12.46 | 27.62 | 2 | 0 | 1116 | 2.59/7.44 |
| source-first/0/shore-swim | 1302 | 3.80 | 4.66 | 5.32 | 20.87 | 1 | 0 | 545 | 1.35/3.64 |
| source-first/0/boat | 2520 | 1.95 | 2.90 | 3.53 | 9.19 | 0 | 0 | 173 | 0.73/1.86 |
| source-first/0/red-entry | 571 | 8.67 | 10.07 | 11.52 | 17.84 | 1 | 0 | 653 | 1.77/8.47 |
| source-first/0/forest | 536 | 9.15 | 11.39 | 15.28 | 28.23 | 3 | 0 | 507 | 1.87/8.96 |
| source-first/0/hill | 578 | 8.53 | 10.33 | 16.38 | 22.98 | 5 | 0 | 345 | 1.53/8.36 |
| source-first/0/rim | 666 | 7.43 | 8.63 | 10.84 | 17.16 | 2 | 0 | 313 | 1.41/7.25 |
| source-first/0/gallery | 725 | 6.79 | 8.30 | 9.71 | 17.35 | 1 | 0 | 604 | 1.77/6.61 |
| source-first/1/walking | 664 | 7.35 | 10.30 | 11.85 | 20.76 | 3 | 0 | 1124 | 2.64/7.21 |
| source-first/1/shore-swim | 1289 | 3.78 | 4.70 | 5.98 | 10.81 | 0 | 0 | 539 | 1.21/3.63 |
| source-first/1/boat | 2817 | 1.62 | 2.69 | 3.34 | 6.39 | 0 | 0 | 170 | 0.67/1.49 |
| source-first/1/red-entry | 562 | 8.84 | 9.81 | 11.66 | 21.13 | 3 | 0 | 648 | 1.79/8.63 |
| source-first/1/forest | 538 | 9.21 | 10.87 | 13.51 | 25.09 | 3 | 0 | 485 | 1.82/8.96 |
| source-first/1/hill | 584 | 8.49 | 9.80 | 11.67 | 27.47 | 3 | 0 | 337 | 1.48/8.37 |
| source-first/1/rim | 663 | 7.49 | 8.55 | 10.54 | 18.01 | 2 | 0 | 312 | 1.38/7.31 |
| source-first/1/gallery | 716 | 6.88 | 8.26 | 10.17 | 15.59 | 0 | 0 | 609 | 1.77/6.70 |
| candidate-first/0/walking | 520 | 7.90 | 10.79 | 18.74 | 789.39 | 8 | 1 | 1116 | 2.06/7.73 |
| candidate-first/0/shore-swim | 1082 | 3.76 | 4.64 | 6.78 | 816.64 | 1 | 1 | 549 | 1.26/3.59 |
| candidate-first/0/boat | 2608 | 1.65 | 2.72 | 3.72 | 143.20 | 2 | 2 | 173 | 0.70/1.52 |
| candidate-first/0/red-entry | 381 | 8.80 | 10.84 | 19.38 | 1186.44 | 7 | 2 | 666 | 1.77/8.59 |
| candidate-first/0/forest | 503 | 9.77 | 12.06 | 13.58 | 35.99 | 4 | 1 | 500 | 1.86/9.57 |
| candidate-first/0/hill | 527 | 9.45 | 10.66 | 12.46 | 23.49 | 2 | 0 | 353 | 1.56/9.29 |
| candidate-first/0/rim | 661 | 7.53 | 8.63 | 10.14 | 19.09 | 2 | 0 | 310 | 1.37/7.32 |
| candidate-first/0/gallery | 679 | 6.99 | 8.85 | 14.93 | 137.29 | 2 | 1 | 611 | 1.81/6.80 |
| candidate-first/1/walking | 620 | 7.91 | 11.00 | 12.33 | 20.34 | 2 | 0 | 1122 | 2.73/7.72 |
| candidate-first/1/shore-swim | 1251 | 3.92 | 4.87 | 6.26 | 10.52 | 0 | 0 | 546 | 1.28/3.74 |
| candidate-first/1/boat | 2377 | 1.97 | 3.28 | 4.03 | 10.73 | 0 | 0 | 174 | 0.80/1.50 |
| candidate-first/1/red-entry | 578 | 8.54 | 10.54 | 12.51 | 25.12 | 2 | 0 | 653 | 2.45/8.34 |
| candidate-first/1/forest | 512 | 9.63 | 12.24 | 16.61 | 29.03 | 5 | 0 | 490 | 2.86/9.39 |
| candidate-first/1/hill | 528 | 9.28 | 11.16 | 15.33 | 23.81 | 5 | 0 | 339 | 2.46/9.07 |
| candidate-first/1/rim | 667 | 7.38 | 8.77 | 11.28 | 19.41 | 2 | 0 | 309 | 2.00/7.24 |
| candidate-first/1/gallery | 720 | 6.87 | 8.34 | 11.27 | 22.04 | 2 | 0 | 615 | 2.42/6.63 |
| candidate-warmup-first/0/walking | 650 | 7.46 | 10.63 | 13.08 | 19.95 | 2 | 0 | 1117 | 3.15/7.16 |
| candidate-warmup-first/0/shore-swim | 1344 | 3.64 | 4.88 | 5.83 | 16.21 | 0 | 0 | 545 | 1.50/3.39 |
| candidate-warmup-first/0/boat | 2419 | 1.96 | 3.17 | 3.79 | 7.62 | 0 | 0 | 174 | 0.81/1.75 |
| candidate-warmup-first/0/red-entry | 575 | 8.57 | 10.48 | 12.20 | 25.32 | 2 | 0 | 661 | 2.75/8.35 |
| candidate-warmup-first/0/forest | 509 | 9.70 | 12.36 | 15.02 | 30.16 | 5 | 0 | 498 | 2.97/9.49 |
| candidate-warmup-first/0/hill | 519 | 9.27 | 12.29 | 19.47 | 38.06 | 9 | 1 | 347 | 2.48/9.07 |
| candidate-warmup-first/0/rim | 664 | 7.42 | 8.93 | 13.68 | 21.66 | 3 | 0 | 309 | 1.80/7.21 |
| candidate-warmup-first/0/gallery | 703 | 6.98 | 8.85 | 11.32 | 18.02 | 1 | 0 | 614 | 2.35/6.76 |
| candidate-warmup-first/1/walking | 589 | 8.12 | 12.49 | 17.94 | 21.07 | 7 | 0 | 1127 | 3.43/7.59 |
| candidate-warmup-first/1/shore-swim | 1229 | 3.88 | 5.70 | 8.28 | 19.39 | 1 | 0 | 544 | 1.51/3.60 |
| candidate-warmup-first/1/boat | 2120 | 2.13 | 3.93 | 5.17 | 18.87 | 1 | 0 | 178 | 0.90/1.53 |
| candidate-warmup-first/1/red-entry | 540 | 9.09 | 11.56 | 15.03 | 18.54 | 4 | 0 | 645 | 2.41/8.73 |
| candidate-warmup-first/1/forest | 506 | 9.70 | 12.22 | 16.56 | 30.16 | 5 | 0 | 489 | 2.97/9.48 |
| candidate-warmup-first/1/hill | 529 | 9.27 | 11.29 | 14.42 | 27.00 | 5 | 0 | 339 | 2.53/9.07 |
| candidate-warmup-first/1/rim | 667 | 7.37 | 9.04 | 13.03 | 21.86 | 1 | 0 | 309 | 1.96/7.20 |
| candidate-warmup-first/1/gallery | 724 | 6.79 | 8.45 | 10.87 | 20.24 | 1 | 0 | 615 | 2.24/6.60 |
| candidate-cache-disabled/0/walking | 593 | 7.75 | 12.21 | 19.64 | 140.16 | 7 | 2 | 1117 | 3.63/7.15 |
| candidate-cache-disabled/0/shore-swim | 969 | 4.32 | 7.97 | 10.57 | 402.85 | 2 | 2 | 545 | 1.98/3.63 |
| candidate-cache-disabled/0/boat | 2181 | 2.06 | 3.89 | 5.85 | 12.24 | 0 | 0 | 173 | 0.85/1.75 |
| candidate-cache-disabled/0/red-entry | 475 | 8.72 | 11.34 | 24.30 | 607.64 | 9 | 3 | 645 | 2.67/8.43 |
| candidate-cache-disabled/0/forest | 487 | 9.19 | 11.56 | 18.11 | 423.92 | 5 | 2 | 490 | 2.69/8.96 |
| candidate-cache-disabled/0/hill | 497 | 9.38 | 12.84 | 21.57 | 101.71 | 8 | 2 | 346 | 2.29/9.24 |
| candidate-cache-disabled/0/rim | 678 | 7.18 | 9.04 | 13.15 | 22.60 | 3 | 0 | 309 | 1.99/7.03 |
| candidate-cache-disabled/0/gallery | 693 | 7.03 | 9.16 | 11.88 | 32.40 | 2 | 0 | 610 | 2.54/6.84 |
| candidate-cache-disabled/1/walking | 571 | 8.02 | 12.62 | 18.07 | 147.88 | 8 | 1 | 1124 | 3.58/7.49 |
| candidate-cache-disabled/1/shore-swim | 1154 | 4.09 | 6.45 | 7.84 | 15.97 | 0 | 0 | 542 | 1.83/3.72 |
| candidate-cache-disabled/1/boat | 2412 | 1.90 | 3.23 | 4.24 | 34.62 | 1 | 1 | 174 | 0.82/1.42 |
| candidate-cache-disabled/1/red-entry | 562 | 8.68 | 10.26 | 12.61 | 90.42 | 2 | 1 | 654 | 2.22/8.46 |
| candidate-cache-disabled/1/forest | 507 | 9.69 | 11.83 | 15.19 | 29.58 | 4 | 0 | 490 | 2.80/9.55 |
| candidate-cache-disabled/1/hill | 540 | 9.20 | 10.64 | 12.52 | 23.16 | 3 | 0 | 339 | 2.20/9.00 |
| candidate-cache-disabled/1/rim | 669 | 7.38 | 8.81 | 10.93 | 20.26 | 2 | 0 | 308 | 2.02/7.20 |
| candidate-cache-disabled/1/gallery | 726 | 6.80 | 8.25 | 9.90 | 16.74 | 1 | 0 | 613 | 2.41/6.60 |
