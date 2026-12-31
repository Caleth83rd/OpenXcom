#!/bin/sh
# Compiles and runs the headless Target body/distance checks. Needs g++ (or c++) only.
# Run from the OpenXcom repo root AFTER target_body.patch is applied. Does not need the game built.
set -e
D="$(cd "$(dirname "$0")" && pwd)"
H=src/Savegame/Target.h; C=src/Savegame/Target.cpp
grep -q "DISTANCE_UNREACHABLE" "$H" || { echo "target_body.patch is not applied; nothing to test."; exit 1; }
CXX="${CXX:-g++}"; command -v "$CXX" >/dev/null || CXX=c++
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
mkdir -p "$W/src/Savegame" "$W/src/Engine"
cp "$H" "$W/src/Savegame/Target.h"
printf '#pragma once\nnamespace YAML{struct YamlNodeReader{};struct YamlNodeWriter{};}\n' > "$W/src/Engine/Yaml.h"
awk '/^double Target::getDistance\(double lon, double lat\) const/{f=1;next} f{print} f&&/^}/{exit}' "$C" > "$W/getdistance_body.inc"
[ -s "$W/getdistance_body.inc" ] || { echo "Could not extract Target::getDistance(lon, lat) from $C"; exit 1; }
cp "$D/test_target_body.cpp" "$W/test.cpp"
( cd "$W" && "$CXX" -std=c++17 -Wall -Wextra -I. test.cpp -o t && ./t )
