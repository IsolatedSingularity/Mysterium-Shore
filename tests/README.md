# Tests

- `unit/test_progression.gd`: verifies monotonic, clamped chasm influence at route landmarks.
- `unit/test_resource_catalog.gd`: verifies one-load cache behavior for resources and OBJ meshes.
- `unit/test_horror_direction.gd`: locks the 520 km skyline lighthouse distance, 470,880 m height, delayed 90-degree watch bend, monotonic score buildup, and separate breathing surge.
- `unit/test_atmosphere.gd`: verifies full night/day lighting plus calm, building, squall, and clearing states inside the 18-second weather cycle.
- `integration/smoke_test.gd`: loads the real entry scene, settles physics, verifies the modular world, normal-to-stretched trees, shader-shaped rain, 1,350 km camera range, adaptive score layers, audio peak limiting, and the plane-free six-chamber abyss with 52 teeth.
- `integration/time_sequence_test.gd`: runs the real scene long enough to verify all four weather states, a live day/night change, and monotonic drone pressure while the player remains at the abyss lip.
- `integration/collision_sequence_test.gd`: settles the player across ten generated road spans and rejects the removed terminal/full-width blocker colliders.

Run the checks with a matching Godot 4.7.1 executable:

```powershell
godot.exe --headless --log-file .godot\test_progression.log --path . -s tests\unit\test_progression.gd
godot.exe --headless --log-file .godot\test_resource_catalog.log --path . -s tests\unit\test_resource_catalog.gd
godot.exe --headless --log-file .godot\test_horror_direction.log --path . -s tests\unit\test_horror_direction.gd
godot.exe --headless --log-file .godot\test_atmosphere.log --path . -s tests\unit\test_atmosphere.gd
godot.exe --headless --log-file .godot\test_smoke.log --path . -s tests\integration\smoke_test.gd
godot.exe --headless --audio-driver Dummy --log-file .godot\test_time_sequence.log --path . -s tests\integration\time_sequence_test.gd
godot.exe --headless --audio-driver Dummy --log-file .godot\test_collision_sequence.log --path . -s tests\integration\collision_sequence_test.gd
```

The integration test prints `SMOKE_PASS` and exits `0` on success. Test and capture exits stop active audio, release the generated world, and clear the resource catalog before quitting; the Windows certificate-store warning is an environment-level Godot message and does not indicate a project failure.
