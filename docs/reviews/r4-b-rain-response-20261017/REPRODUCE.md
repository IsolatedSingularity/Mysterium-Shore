# Review and rollback

Codex / GPT-6 / SAME CHAT. Review this R4-B candidate before authorizing further art tuning. The separately requested water-transparency/shoreline correction remains next; Hydra, chasm-interface and R5 work are unchanged.

The ordinary playable entry point is the root `Launch_Mysterium_Shore.bat`. Its verifier binds the EXE, nomination, source receipt and root runtime inventory. The report records whether installation completed. The producing runtime is `7038f240b2276bb8623611228fb7170efd586430`; later commits only package evidence and installation metadata.

```powershell
& 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\Launch_Mysterium_Shore.bat'
```

The independent pre-task rollback continues to launch the exact October 16 coastal build with its own verified source. It does not need the newly integrated root source and does not overwrite it.

```powershell
& 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\artifacts\r4-b-grounded-weather-20261017\artifacts\grounded-20261017\rollback\Launch_PreTask_R4B_Rollback.bat'
```

The older A/Hydra rollback remains at `artifacts/unified-playable-20261016/rollback/Launch_A_Hydra_Rollback.bat`. All 224 pre-task protected originals and 550 complete prior-rollback entries were verified before work. Additional exact pre-promotion copies are retained in this task's ignored `artifacts/rain-response-20261017/pre-promotion/`. Do not delete or overwrite these packets.

To check a deliberate runtime-only reversal of this continuation on its branch, inspect status/current work first. This excludes the earlier grounded-weather changes and preserves all new tests/docs/evidence. Applying the reversal intentionally invalidates the candidate's source receipt and requires a separately re-exported/nominated build; it is not a launcher workaround.

```powershell
$task = 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\artifacts\r4-b-rain-response-20261017'
git -C $task apply --reverse --check -- "$task\docs\reviews\r4-b-rain-response-20261017\evidence\runtime-forward.patch"
# Only after reviewing current ownership and the successful check:
git -C $task apply --reverse -- "$task\docs\reviews\r4-b-rain-response-20261017\evidence\runtime-forward.patch"
```

Focused checks use the existing safety/coastal/contacts/startup scripts plus `tests/integration/r4b_rain_response.gd`. Set their output variables to fresh absolute paths, using the recipes in the preceding grounded-weather packet. New response diagnostics use `R4B_RESPONSE_OUT`. `r4b_rain_motion.gd` uses `R4B_GROUNDED_MEDIA_OUT` with `--fixed-fps 30 --write-movie <absolute AVI>`. Keep its weather at 1x. Native movie capture must not run concurrently with performance measurement.

`tools/qa/r4b_rain_delivery.py` retains the exact snapshot/freeze/stage/promotion procedure; `r4b_rain_evidence.py` retains image/profile/clip processing. They are dated delivery tools, not a general release service. Do not rerun immutable snapshots or overwrite published media. No production dependency was introduced. Retained first-attempt failures and shader-cache restriction logs explain why those timings are not normal-cache performance.
