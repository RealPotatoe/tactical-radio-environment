#include "script_component.hpp"
/*
 * Author: TRE contributors
 * Starts recording a radio transmission for the radio report. Transmissions of other sides are left out, so the report
 * never gives away their frequencies.
 *
 * Arguments:
 * 0: Talker <OBJECT>
 * 1: Radio ID the talker transmits on <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, "ACRE_PRC152_ID_1"] call tre_sys_report_fnc_startTransmission
 *
 * Public: No
 */

params ["_unit", "_radioId"];

if (!GVAR(enabled) || {isNull _unit} || {_radioId == ""}) exitWith {};
if (_unit != acre_player && {side group _unit != side group acre_player}) exitWith {};

[_unit] call FUNC(stopTransmission);

private _clock = systemTimeUTC select [3, 3] apply {[_x, 2] call CBA_fnc_formatNumber};
GVAR(active) set [netId _unit + str _unit, [_unit, [
    ["FROM", "SENT"] select (_unit == acre_player),
    [time, serverTime] select isMultiplayer,
    0,
    _radioId,
    "",
    _unit distance acre_player,
    "",
    "",
    createHashMap,
    [],
    diag_tickTime,
    _clock joinString ":"
]]];
