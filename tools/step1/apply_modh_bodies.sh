#!/bin/sh
# Run from OpenXcom repo root. Adds RuleBody storage and getters to src/Mod/Mod.h.
set -e
F=src/Mod/Mod.h
grep -q "RuleBody" "$F" && { echo "Mod.h already has RuleBody"; exit 0; }
grep -q "^class RuleGlobe;" "$F" || { echo "anchor 'class RuleGlobe;' not found in $F"; exit 1; }
grep -qE "^[[:space:]]*RuleGlobe \*_globe;" "$F" || { echo "anchor 'RuleGlobe *_globe;' not found in $F"; exit 1; }
grep -qE "^[[:space:]]*RuleGlobe \*getGlobe\(\) const;" "$F" || { echo "anchor 'RuleGlobe *getGlobe() const;' not found in $F"; exit 1; }
sed -i 's/^class RuleGlobe;/class RuleGlobe;\nclass RuleBody;/' "$F"
sed -i 's/^\([[:space:]]*\)RuleGlobe \*_globe;/&\n\1std::map<std::string, RuleBody*> _bodies;/' "$F"
sed -i 's/^\([[:space:]]*\)RuleGlobe \*getGlobe() const;/&\n\1\/\/\/ Gets the rules for a body other than Earth.\n\1const RuleBody *getBody(const std::string \&id) const;\n\1\/\/\/ Gets all bodies from the bodies list.\n\1const std::map<std::string, RuleBody*> \&getBodies() const;/' "$F"
grep -n "RuleBody" "$F"
