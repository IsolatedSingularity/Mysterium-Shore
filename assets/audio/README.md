# Environmental audio

Audio is grouped by its runtime role:

- `ambience/`: wind, shore, and cliff resonance beds.
- `abyss/`: hollow wind, evolving deep drone, and earth groan.
- `maritime/`: distant lighthouse foghorn.
- `vehicles/`: hazard relay and cooling-engine ticks.
- `weather/`: power-line wind tone.

`res://src/audio/ambience_director.gd` loads these through the resource catalog and builds `Wind`, `Shore`, `Hollow`, and `Maritime` buses. Chasm proximity brings the creepy drone forward as an adaptive score, adds a phase-offset detuned variation, and slightly yields competing weather and resonance layers. Slow bus compression preserves the evolving movement; the master hard limiter catches only final peaks.
