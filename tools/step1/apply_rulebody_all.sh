#!/bin/sh
# Run from the OpenXcom repo root on feature/multiglobe-step1.
# Applies the RuleBody loader: Mod.cpp patch, Mod.h edits, and the CMake source entry.
set -e
D="$(cd "$(dirname "$0")" && pwd)"
git apply "$D/mod_cpp_bodies.patch"
sh "$D/apply_modh_bodies.sh"
C=src/CMakeLists.txt
grep -q "Mod/RuleBody.cpp" "$C" && { echo "CMake already lists RuleBody.cpp"; exit 0; }
grep -q "^  Mod/RuleBaseFacility.cpp" "$C" || { echo "anchor 'Mod/RuleBaseFacility.cpp' not found in $C"; exit 1; }
sed -i 's|^  Mod/RuleBaseFacility.cpp|&\n  Mod/RuleBody.cpp|' "$C"
grep -n "RuleBody" "$C"
