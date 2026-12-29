#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

// Finished transmissions, oldest first, and the running ones by radio ID
GVAR(entries) = [];
GVAR(active) = createHashMap;

[
    QGVAR(enabled),
    "CHECKBOX",
    [LLSTRING(enabled_displayName), LLSTRING(enabled_description)],
    "TRE",
    true,
    1
] call CBA_fnc_addSetting;

ADDON = true;
