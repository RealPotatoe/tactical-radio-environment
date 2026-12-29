#include "script_component.hpp"
/*
 * Author: TRE contributors
 * Finishes the recording of a radio transmission.
 *
 * Arguments:
 * 0: Talker <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player] call tre_sys_report_fnc_stopTransmission
 *
 * Public: No
 */

params ["_unit"];

private _key = netId _unit + str _unit;
private _found = GVAR(active) get _key;
if (isNil "_found") exitWith {};

// Radio data and signal are still there when the stop events are raised
[] call FUNC(sample);
GVAR(active) deleteAt _key;

private _entry = _found select 1;
_entry set [ENTRY_DURATION, diag_tickTime - (_entry select ENTRY_START)];
GVAR(entries) pushBack _entry;
if (count GVAR(entries) > MAX_ENTRIES) then {
    GVAR(entries) deleteAt 0;
};
