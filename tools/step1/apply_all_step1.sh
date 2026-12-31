#!/bin/sh
# Applies every step 1 change in order. Safe to rerun: finished steps are skipped.
# Run from the OpenXcom repo root on feature/multiglobe-step1 (never main).
# Does not build. Does not commit. Use tools/step1/check_patches.sh to see status first.
D="$(cd "$(dirname "$0")" && pwd)"
sh "$D/check_patches.sh" || { echo "Stopping: fix the items above first. Nothing was changed."; exit 1; }
set -e

apply_patch() {
  if git apply --check --reverse "$D/$1" >/dev/null 2>&1; then echo "skip   $1 (already applied)"
  else git apply "$D/$1" && echo "applied $1"; fi
}

apply_patch mod_cpp_bodies.patch
apply_patch target_body.patch
apply_patch step1b/globe_forward_land_tests.patch
apply_patch step1b/alienmission_ruleglobe.patch
apply_patch step1b/geoscapestate_pass_ruleglobe.patch

if grep -q "class RuleBody;" src/Mod/Mod.h; then echo "skip   Mod.h edits (already applied)"
else sh "$D/apply_modh_bodies.sh" && echo "applied Mod.h edits"; fi

if grep -q "Mod/RuleBody.cpp" src/CMakeLists.txt; then echo "skip   CMake entry (already applied)"
else sed -i 's|^  Mod/RuleBaseFacility.cpp|&\n  Mod/RuleBody.cpp|' src/CMakeLists.txt && echo "applied CMake entry"; fi

if grep -q "RuleGlobe" src/Savegame/AlienMission.h; then echo "skip   AlienMission.h edit (already applied)"
else
  sed -i 's/const Globe &globe/const RuleGlobe \&globe/g; s/const Globe& globe/const RuleGlobe\& globe/g; s/^class Globe;/class RuleGlobe;/' src/Savegame/AlienMission.h
  echo "applied AlienMission.h edit"
fi

echo "Done. Next: build, then run: sh tools/step1/tests/run_geometry_tests.sh"
