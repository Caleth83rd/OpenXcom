# tools/step1 guide

Patches and scripts for the multi-globe work on `feature/multiglobe-step1` (based on `oxce-plus`). `main` must stay untouched. Nothing here has been through a full build or runtime test: each patch was only checked with `git apply --check` against copies of the source files, and some logic was compiled in a small stub harness.

Run everything from the repo root.

## Order of use

1. Build the unmodified `oxce-plus` branch first, so any dependency problem is not confused with a problem in these changes. (The build uses CMake; see `src/CMakeLists.txt`.)
2. Apply the RuleBody loader: `sh tools/step1/apply_rulebody_all.sh`
3. Apply the Target body field: `git apply tools/step1/target_body.patch`
4. Apply the step 1b forwarding patches (kept in the design repo, `tools/patches/`; see its `tools/README.md`).
5. Build and test (see the checks below).

The commits `ad86d8d` (headless land/polygon tests in `RuleGlobe`) and `78eba5b` (`RuleBody.h/.cpp` and these scripts) are already in the branch history; the scripts below change files that those commits do not.

## Files

### src/Mod/RuleBody.h / RuleBody.cpp (committed source, not in this folder)
Per-body rules: ID, radius in km (default 6371), a `RuleGlobe`, and colours. `RuleBody::load` saves and restores the six Globe colour statics around `RuleGlobe` loading. Globe still draws from those statics, so per-body drawing is unfinished. These files compile only after they are added to the build (next entry).

### apply_rulebody_all.sh
One-step loader install. It runs, in order:
1. `git apply tools/step1/mod_cpp_bodies.patch` (Mod.cpp loader changes).
2. `sh tools/step1/apply_modh_bodies.sh` (Mod.h edits).
3. Adds `Mod/RuleBody.cpp` to `mod_src` in `src/CMakeLists.txt`, after `Mod/RuleBaseFacility.cpp`. This is required: CMake lists sources by name, so an unlisted file is not built.

Not repeatable: a second run fails at step 1 because the patch is already applied. If it stops partway, use `git status` and `git diff` to see what landed, and `git checkout -- <file>` to undo a file before rerunning. It prints the added lines at the end so you can see what changed.

### mod_cpp_bodies.patch
Adds the `bodies:` list loading to `Mod.cpp`. Applied by `apply_rulebody_all.sh`; apply by hand only if you skip that script.

### apply_modh_bodies.sh
Inserts three things in `Mod.h`: `class RuleBody;`, a `std::map<std::string, RuleBody*> _bodies;` member, and `getBody` / `getBodies` accessors. It finds its places by matching existing lines (`class RuleGlobe;`, `RuleGlobe *_globe;`, `RuleGlobe *getGlobe() const;`). It was run on a real `Mod.h` and all three matched. If upstream changes those lines, it will stop with a message instead of guessing.

### target_body.patch
Adds `std::string _body` to `Target` (empty means Earth/default), `getBody`/`setBody`, and saves `body` only when non-empty so old saves load unchanged. `getDistance(const Target*)` returns `Target::DISTANCE_UNREACHABLE` (2*pi) when the bodies differ. The value is finite on purpose: detection code converts distance to an int, and infinity would be undefined behavior; 2*pi converts to 21599 nautical units, beyond any radar range.

Known gaps:
- `getDistance(lon, lat)` is not body-aware; it is used by `MovingTarget::move()` and `Base::getDistance(lon, lat)` in `GeoscapeState.cpp`.
- `MovingTarget::setDestination` does not refuse a destination on another body, so a craft would fly along its own body's coordinates.
- No orbit flag yet.
- Nothing sets `_body` yet, so the patch changes no behavior until Craft, Ufo, Base and the loader use it.

## Checks once it builds
1. Game starts with the stock mod and Earth looks and behaves exactly as before. This is the most important check.
2. A mod with the Luna `bodies:` sample (`design/bodies_yaml_luna_sample.md` in the design repo) loads without errors.
3. Old saves load; a new save only gains a `body` key on targets that set one.
4. UFOs land and craft find land and sea as before (step 1b forwarding).

## Removing it
Everything here is a patch on top of `oxce-plus`. To drop it, reset the branch to the commit before the patches were applied, or `git checkout -- <file>` for the files they touched (`src/Mod/Mod.cpp`, `src/Mod/Mod.h`, `src/CMakeLists.txt`, `src/Savegame/Target.h`, `src/Savegame/Target.cpp`, plus the step 1b files).
