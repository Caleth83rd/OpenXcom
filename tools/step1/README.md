# tools/step1 guide

Patches and scripts for the multi-globe work on `feature/multiglobe-step1` (based on `oxce-plus`). `main` must stay untouched. Nothing here has been through a full game build or runtime test. Each patch was checked with `git apply --check` against copies of the source files, and the Target logic was compiled and run in a small headless test.

Run everything from the repo root.

## Quick use

```
sh tools/step1/check_patches.sh      # read-only status of every change
sh tools/step1/apply_all_step1.sh    # applies everything; safe to rerun
sh tools/step1/tests/run_geometry_tests.sh   # headless Target/distance checks (needs only g++)
```

Then build the game with CMake. Build the unmodified `oxce-plus` branch first so a dependency problem is not confused with a problem in these changes.

`apply_all_step1.sh` runs `check_patches.sh` first and stops without changing anything if a patch no longer applies or an anchor line is missing. It does not build and does not commit. Review with `git diff` and commit yourself.

## What gets applied (in order)

1. `mod_cpp_bodies.patch`: `bodies:` list loading in `Mod.cpp`.
2. `target_body.patch`: body field and cross-body distance on `Target`.
3. `step1b/globe_forward_land_tests.patch`: `Globe` forwards polygon and land tests to `RuleGlobe`.
4. `step1b/alienmission_ruleglobe.patch`: `AlienMission` takes a `RuleGlobe` instead of a `Globe`.
5. `step1b/geoscapestate_pass_ruleglobe.patch`: `GeoscapeState` passes the `RuleGlobe` through.
6. `apply_modh_bodies.sh`: three insertions in `Mod.h` (forward declaration, `_bodies` map, `getBody`/`getBodies`), found by matching existing lines.
7. A line adding `Mod/RuleBody.cpp` to `mod_src` in `src/CMakeLists.txt`. Required: CMake lists sources by name, so an unlisted file is not built.
8. A `sed` edit of `src/Savegame/AlienMission.h` (Globe to RuleGlobe in signatures and the forward declaration).

Steps 1 to 5 touch different files, so they are independent of each other. The step 1b patches rely on `RuleGlobe` having `getPolygonFromLonLat`, `insideLand` and `insideFakeUnderwaterTexture` (commit `ad86d8d`); the check script verifies this.

## Files in this folder

- `check_patches.sh`: read-only. Reports per change: already applied, applies cleanly, or FAILS. Also checks the branch is not `main`, that `RuleBody.h/.cpp` exist, and that the anchor lines for the scripted edits are present. Exit code 0 means no problems. Run it again after pulling upstream changes to see which patches went stale.
- `apply_all_step1.sh`: the applier described above.
- `apply_modh_bodies.sh`: used by the applier; can be run alone.
- `apply_rulebody_all.sh`: older single-purpose script (loader only). Superseded by `apply_all_step1.sh`. It is not repeatable, so prefer the newer script.
- `tests/run_geometry_tests.sh` and `tests/test_target_body.cpp`: copy the patched `Target.h` and the real `getDistance(lon, lat)` body into a temp folder with a stub YAML header, compile with `g++ -Wall -Wextra`, and run 10 checks (same-body distances, unreachable cross-body distance, symmetry, finite int conversion, body get/set). They do not need the game built and do not test save/load of the `body` key.
- `src/Mod/RuleBody.h` / `RuleBody.cpp` (in `src/`, committed earlier): per-body rules (ID, radius in km, `RuleGlobe`, colours). `RuleBody::load` saves and restores the six Globe colour statics around `RuleGlobe` loading. Globe still draws from those statics, so per-body drawing is unfinished.

## Known gaps (not covered by any script)

- `Target::getDistance(lon, lat)` is not body-aware; `MovingTarget::move()` and `Base::getDistance(lon, lat)` in `GeoscapeState.cpp` use it.
- `MovingTarget::setDestination` does not refuse a destination on another body.
- Nothing sets `Target::_body` yet, so the patch changes no behavior until Craft, Ufo, Base and the loader use it.
- No orbit flag yet.

## Checks once it builds
1. The game starts with the stock mod and Earth looks and behaves exactly as before. This is the most important check.
2. A mod with the Luna `bodies:` sample (`design/bodies_yaml_luna_sample.md` in the design repo) loads without errors.
3. Old saves load; a new save only gains a `body` key on targets that set one.
4. UFOs land and craft find land and sea as before (step 1b forwarding).

## Removing it
Everything here is a patch on top of `oxce-plus`. To drop it, reset the branch to the commit before the patches were applied, or `git checkout -- <file>` for the files touched: `src/Mod/Mod.cpp`, `src/Mod/Mod.h`, `src/CMakeLists.txt`, `src/Savegame/Target.h`, `src/Savegame/Target.cpp`, `src/Savegame/AlienMission.h`, `src/Savegame/AlienMission.cpp`, `src/Geoscape/Globe.cpp`, `src/Geoscape/GeoscapeState.cpp`.
