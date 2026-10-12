# R2 destruction and aftermath revision

Codex / Astra High requested (actual model setting not independently verified) /
NEW CHAT implementation; SAME CHAT for review. Hybrid, R2 REVISE.

BASELINE: `696f2e38d052e4ce8a53633c809c8551cdab3bd3`, successor
`codex/r2-destruction-aftermath`; canonical remains `938ab18311e022e41d515f27e45b22e002ea0081`.
PRESERVE: principal R1 geometry/pose/beam, drowned chamber, water equations and
0.001 m agreement tolerance, 18.5 s pacing, 480x270, FOV 69, accepted apparent
aftermath mass. MODIFY: authored fracture progression and related sound events;
aftermath bearings/ranges, selected identities and pointwise emergence.
FORBID: camera compensation, principal rig changes, replacement renderer/water,
fracture middleware, generic pickup/footstep substitutions, R3 or canonical merge.
ACCEPTANCE VIEWS: existing quick-jump/binding/ascent camera and synchronized audio;
road/respawn fixed 69-degree comparisons, reveal time samples and slow panorama.
STOP CONDITION: complete preview, at most one bounded artistic correction, then
USER VISUAL AND AUDIO REVIEW. No self-acceptance or exhaustive QA.
Zones: chasm_rim, descent_gallery (upper facing only), red_chamber sightline,
coastal_spine and lighthouse_landmark aftermath. Contracts C0, C2, C4, C5, C6, C8.

## Research that determines implementation

- [USGS Ahwiyah analysis](https://www.usgs.gov/publications/rock-fall-dynamics-and-deposition-integrated-analysis-2009-ahwiyah-point-rock-fall):
  detachment, ledge impact and secondary failure are distinct causal stages.
  Use supported joint opening, primary fall, lower shelf impact and induced
  shedding rather than synchronized falling panels.
- [NPS release-point photograph](https://www.nps.gov/media/photo/gallery-item.htm?gid=20472720-155D-4519-3EC386C342AE6F7C&id=204b05b3-155d-4519-3ef0-8c37814fe93f&pg=0):
  inspected in browser. Pale exposed scar contrasts with weathered rock, and the
  runout narrows below the source. Fresh fracture sides and localized dust leave
  the structure readable instead of filling the whole opening with smoke.
- [Mike Higgs / Audiokinetic collision demonstration](https://www.youtube.com/watch?v=l5FL27UAWAI):
  inspected playing video and frames of the building destruction and object
  categorization. Author description ties debris audio to collisions. Distinct
  source positions and event causes inform the authored Godot event ledger.
  No claim of subjective listening; browser video playback does not provide
  audible model input. The Audiokinetic page itself returned 403.
- Godot 4.7 [particle collision](https://docs.godotengine.org/en/4.7/tutorials/3d/particles/collision.html),
  [CPU particles](https://docs.godotengine.org/en/4.7/classes/class_cpuparticles3d.html)
  and [3D sound](https://docs.godotengine.org/en/4.7/classes/class_audiostreamplayer3d.html):
  SDF collision is unavailable in Compatibility. Choose deterministic authored
  large shells and impact events, fixed-seed CPU chips/dust, bounded spatial
  voices and the existing cavern/submersion bus path. An uncontrolled rigid-body
  fracture setup adds reset/collision costs without guaranteeing composition.

## Source selection

Admitted CC0 HQ previews: AlanCat's real cliff rockfall (389303), Mediaman57's
granite-on-granite scrape (347149), cabled_mess's recorded rock grinding (565110).
Rejected as principal source: mixed convenience crash 567249 and unspecified
wall effect 202098, since the original field recordings offer clearer provenance
and independently editable transients. The small-stone BigSoundBank 1022 recording
was researched but not admitted as a heavy-mass substitute.

`assets/audio/destruction/provenance.json` records exact URLs, source hashes,
license, cuts, EQ, pitch and gain. These are compressed public HQ previews, not
lossless originals. Source sampling/measurement is objective; artistic sound
quality remains unverified until actual subjective audition by the user.
