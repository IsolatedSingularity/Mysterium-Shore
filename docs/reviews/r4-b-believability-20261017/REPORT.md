# R4-B environmental believability review, 17 October 2026

**HOLD for Jeff's visual and headphone judgment; revision remains necessary.**
One integrated candidate and one bounded artistic correction are complete. R4-B
is not accepted or closed. The root installation was not promoted.

## Identity and preservation

- Starting local main and pushed rain-response source:
  `940e745df781c57dcda8ae7674837a230cf96981`.
- Producing candidate runtime: `cae41933b42b4fd07699f33a40b7ad4ad07c72f0`.
  Subsequent branch commits contain review evidence only.
- Review branch: `codex/r4-b-environmental-believability-20261017` in
  `IsolatedSingularity/Mysterium-Shore`. Publication was explicitly authorized
  by the attached request; no force push, main integration or executable upload.
- Remote main remains `941703f7bee4075e1a87e4822162bc35ccc9bccb`.
- Staged REVIEW / ART UNACCEPTED EXE SHA256:
  `0a7a86215453abf0a08a863be71776f4fe71347ecd7247e9957ff0bc24123e42`.
- Unchanged root BAT launches runtime `7038f240b2276bb8623611228fb7170efd586430`,
  EXE `fa4c0941c382d3f502d47af3a8d1a91363e98c3800166a2e36be6655b7584cd1`.

Both actual BAT/EXE launches passed their unchanged identity verifiers and
`SMOKE_PASS`. [Preservation](evidence/preservation.json) rehashed 64 root files,
550 independent rollback entries and two historical archives; 12 protected
source owners match the baseline. No other worktree was reset or edited. No
Horror Audio assets were ingested. Generated import/UID churn in this isolated
worktree remains unstaged.

## Experienced changes and remaining failures

Coastal Bayer is exactly 0.96; deep endpoint remains 1.08. Rain streaks are shorter
and narrower with near-camera fading; the shared gust, 1,400 particles, 96 contact
slots and startup RNG transaction remain. Inland mist now separates forest/ridge
layers while the near path and rim remain readable. Lighthouse clearance, eight
towers, Hydra, score, ritual, stairs and global water equations were preserved.

One standing-height beach patch has fine sand/coarse shingle maps at authored
metre scales and actual shallow ridges/rills shared by render, ground sampling
and collision. The substrate reads more clearly than the old scattered circles,
but relief remains restrained and the patch edge can read abruptly. Drainage
loses its explicit oval clipping and straight channel, yet its water margin and
flow remain weak at walking distance. Guardrail and the opening sedan still read
too dark in several views; the abandoned car shows clearer upper panels.

Four ambience-owned spatial rain beds respond to exposed asphalt, metal, wood
and water contacts. Forest wind uses a separate recording through the existing
Wind bus. Existing low-level rain/wind sources received measured source-gain
changes, not a blanket bus boost. The ambient siren now recurs; ritual gain and
timing logic remain distinct. Sand/gravel rain recordings are still missing.
Metal's indoor-roof recording may not suit an exposed car. Siren/forest wind may
remain masked. No human listening occurred, and no audible-quality PASS is claimed.

## Assets and evidence

Inspected actual Poly Haven maps: Sand 02, Charlotte Baglioni, 2.14 m; Coast Sand
03, Rob Tuytel, 3 m. Six 1K JPGs admitted under CC0. Coast Sand 01 was inspected
and rejected for this site. Five Freesound HQ preview recordings were admitted:
wlabarron metal, SamsterBirdies wood, TRP lake and keweldog pines under CC0;
Arctura pavement under CC BY 3.0. Originals, excerpts, processing and hashes are
recorded in `art_source/weather_believability/provenance.json` and
`THIRD_PARTY_NOTICES.md`. These are public MP3 previews, not original WAV masters.

[Media guide](MEDIA.md) links 15 baseline/final native views, historical samples,
four clips, 269.6 seconds of natural weather and unnormalized FLAC mix/stems.
Cameras, 69-degree FOV, daylight, weather clock, rain and wetness fixtures match;
startup-sampled wind bearing differs about 0.013 degrees. Particle, water and
shader TIME phases are not pixel-locked. Historical four-way material is not a
controlled A/B. Actual images and temporal frame samples were inspected, not a
continuous subjective video or headphone audition.

The recording spans rain intensity 0.12–0.93, 250 material observations and two
siren triggers. Master peak is -6.63 dBFS with zero clipped samples. Maritime peak
is only -42.78 dBFS, reinforcing the listening concern. Activity/RMS is evidence
of signal, not proof of convincing audibility.

## Mechanical and performance results

Focused checks passed: 1,213 weather/exposure assertions; 943 beach samples
(maximum mesh/collision error 0.061 mm) and two-way walking; 221 drainage samples,
storage balance and overflow; 2,771 asphalt-contact observations; 5,185 moving
ocean-contact samples; shelter/underwater suppression; preserved RNG state after
17 advances; continuous shelter traversal; camera/raster and bus ownership.
Controller profiles exercised swimming, boat vicinity, red entry, rim and gallery.
They do not certify boat visibility, complete traversal or deferred water optics.

| Uncapped normal-cache traversal | p95 ms | maximum ms | frames >33.3 ms |
| --- | ---: | ---: | ---: |
| Baseline first / repeated | 9.40 / 9.88 | 13.58 / 175.99 | 0 / 1 |
| Candidate first / repeated | 9.87 / 9.89 | 14.20 / 175.14 | 0 / 1 |

Godot 4.7.1, Radeon 860M, Compatibility, 480x270 raster, same uncapped 1280x720
window and eight-section replay; no encoder during profiling. The repeated
red-entry transition produces the retained ~175 ms spike in both sources.
Warm p95 meets 60 fps; 144 fps stretch does not. Initial candidate startup warmup
reached 740.072 ms; historical 532 ms/cache-disabled debt remains. No cold-cache
certification. [Raw profiles and summaries](evidence/performance.json) retain maxima.

Headless contact tests failed and the renderer-dependent response test stalled;
their graphical reruns passed. A first terrain comparison hit separate slate
geometry; owner-specific mesh agreement and independent all-collider walking
resolved that test ambiguity. All failed diagnostics are retained. The broad
static validator still fails the unchanged 548-line `src/core/main.gd` against
its 520-line cap. No acceptance limit was weakened.

Runtime files and rollback: [changed inventory](evidence/runtime-changed-files.json),
[source-only forward patch](source-forward.patch), [reproduction and launch](REPRODUCE.md).
R4-A optics, boat/hull visibility, stair/wall flicker and all listed R5/R6/Hydra
work remain deferred. Further artistic changes require Jeff's review decision.
