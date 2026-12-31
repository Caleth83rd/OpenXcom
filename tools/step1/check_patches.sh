#!/bin/sh
# Reports the state of every step 1 change without modifying anything.
# Run from the OpenXcom repo root. Exit code 0 only if nothing FAILS.
D="$(cd "$(dirname "$0")" && pwd)"
bad=0
say() { printf '%-34s %s\n' "$1" "$2"; }

patch_state() {
  p="$D/$1"
  [ -f "$p" ] || { say "$1" "MISSING patch file"; bad=1; return; }
  if git apply --check --reverse "$p" >/dev/null 2>&1; then say "$1" "already applied"
  elif git apply --check "$p" >/dev/null 2>&1; then say "$1" "applies cleanly"
  else say "$1" "FAILS (source changed or partly edited)"; bad=1; fi
}

echo "Branch: $(git rev-parse --abbrev-ref HEAD 2>/dev/null)"
[ "$(git rev-parse --abbrev-ref HEAD 2>/dev/null)" = "main" ] && { echo "On main: do not apply anything here."; bad=1; }

echo "-- Preconditions"
for f in src/Mod/RuleBody.h src/Mod/RuleBody.cpp; do
  [ -f "$f" ] && say "$f" "present" || { say "$f" "MISSING"; bad=1; }
done
grep -q insideFakeUnderwaterTexture src/Mod/RuleGlobe.h 2>/dev/null \
  && say "RuleGlobe headless land tests" "present" || { say "RuleGlobe headless land tests" "MISSING (commit ad86d8d)"; bad=1; }

echo "-- Patches"
for p in mod_cpp_bodies.patch target_body.patch \
         step1b/globe_forward_land_tests.patch step1b/alienmission_ruleglobe.patch step1b/geoscapestate_pass_ruleglobe.patch; do
  patch_state "$p"
done

echo "-- Scripted edits"
if grep -q "class RuleBody;" src/Mod/Mod.h 2>/dev/null; then say "Mod.h bodies edits" "already applied"
elif grep -q "^class RuleGlobe;" src/Mod/Mod.h && grep -q "RuleGlobe \*_globe;" src/Mod/Mod.h && grep -q "RuleGlobe \*getGlobe() const;" src/Mod/Mod.h; then say "Mod.h bodies edits" "anchors found"
else say "Mod.h bodies edits" "FAILS (anchor lines changed)"; bad=1; fi
if grep -q "Mod/RuleBody.cpp" src/CMakeLists.txt 2>/dev/null; then say "CMake lists RuleBody.cpp" "already applied"
elif grep -q "^  Mod/RuleBaseFacility.cpp" src/CMakeLists.txt 2>/dev/null; then say "CMake lists RuleBody.cpp" "anchor found"
else say "CMake lists RuleBody.cpp" "FAILS (anchor line missing)"; bad=1; fi
if grep -q "RuleGlobe" src/Savegame/AlienMission.h 2>/dev/null; then say "AlienMission.h Globe->RuleGlobe" "already applied"
elif grep -q "const Globe &globe\|const Globe& globe" src/Savegame/AlienMission.h 2>/dev/null; then say "AlienMission.h Globe->RuleGlobe" "will be edited"
else say "AlienMission.h Globe->RuleGlobe" "FAILS (nothing to edit)"; bad=1; fi

[ $bad -eq 0 ] && echo "RESULT: ok" || echo "RESULT: problems found"
exit $bad
