#include "script_component.hpp"
/*
 * Author: TRE contributors
 * A radio channel as one piece of text for the radio report.
 *
 * Arguments:
 * 0: Channel data <HASH>
 * 1: Transmit side (true) or receive side (false) <BOOL>
 *
 * Return Value:
 * Text <STRING>
 *
 * Example:
 * [["ACRE_PRC152_ID_1", "getCurrentChannelData"] call tre_sys_data_fnc_dataEvent, true] call tre_sys_report_fnc_channelText
 *
 * Public: No
 */

params ["_data", "_transmit"];

if (isNil "_data") exitWith { "no channel" };

private _value = {
    params ["_name", "_default"];
    private _found = HASH_GET(_data,_name);
    if (isNil "_found") then { _default } else { _found }
};
private _frequency = [["frequencyRX", "frequencyTX"] select _transmit, 0] call _value;
private _tone = [["CTCSSRx", "CTCSSTx"] select _transmit, 0] call _value;
private _encrypted = (["encryption", 0] call _value) isEqualTo 1;

private _parts = [
    ["RX", "TX"] select _transmit,
    _frequency toFixed 5,
    ["modulation", "-"] call _value,
    if (_encrypted) then { format ["encrypted(key %1)", ["TEK", "?"] call _value] } else { "plain" },
    format ["tone %1", _tone]
];
if (_transmit) then {
    _parts pushBack format ["%1mW", ["power", 0] call _value];
};
_parts joinString " "
