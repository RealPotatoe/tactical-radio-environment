#include "script_component.hpp"
/*
 * Author: TRE contributors
 * Checks every running transmission against the radios of the player and notes for each why it is heard or not. Of
 * several radios, the one closest to hearing it counts.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tre_sys_report_fnc_sample
 *
 * Public: No
 */

if (count GVAR(active) == 0) exitWith {};

private _myRadios = [] call EFUNC(sys_data,getPlayerRadioList);
private _lost = [];
{
    _y params ["_unit", "_entry"];
    private _age = diag_tickTime - (_entry select ENTRY_START);
    if (isNull _unit || {_age > MAX_DURATION}) then {
        _lost pushBack _x;
        continue;
    };
    private _txId = _entry select ENTRY_TX;
    private _known = [_txId] call EFUNC(sys_radio,radioExists);
    if (_known) then {
        _entry set [ENTRY_TX_DATA, [[_txId, "getCurrentChannelData"] call EFUNC(sys_data,dataEvent), true] call FUNC(channelText)];
    };
    if ((_entry select ENTRY_KIND) == "SENT") then { continue; };

    // Signals are calculated in the background: the first moments say nothing
    if (_age < SETTLE_TIME) then { continue; };

    private _best = [100, ["noRadio", 0], ""];
    if (!_known) then {
        _best = [0, ["unknownRadio", 0], ""];
    } else {
        {
            private _result = [_unit, _txId, _x] call FUNC(checkLink);
            if ((_result select 0) < (_best select 0)) then {
                _best = [_result select 0, _result select [1, 2], _x, _result select 3];
            };
        } forEach _myRadios;
    };
    _best params ["", "_result", "_rxId", ["_rxText", ""]];
    _result params ["_code", "_dbm"];
    _entry set [ENTRY_RX, _rxId];
    _entry set [ENTRY_RX_DATA, _rxText];
    private _codes = _entry select ENTRY_CODES;
    _codes set [_code, (_codes getOrDefault [_code, 0]) + 1];
    if (_dbm < 0 && {_dbm > -500}) then {
        private _range = _entry select ENTRY_DBM;
        if (_range isEqualTo []) then {
            _entry set [ENTRY_DBM, [_dbm, _dbm]];
        } else {
            _entry set [ENTRY_DBM, [(_range select 0) min _dbm, (_range select 1) max _dbm]];
        };
    };
} forEach GVAR(active);

{
    GVAR(active) deleteAt _x;
} forEach _lost;
