#include "script_component.hpp"
/*
 * Author: TRE contributors
 * Why the player hears a transmission on one of their radios, or does not. Whether it is heard comes from the
 * receiving radio itself (its list of heard transmissions), the reason from comparing both radios.
 *
 * Arguments:
 * 0: Talker <OBJECT>
 * 1: Transmitting radio ID <STRING>
 * 2: Receiving radio ID <STRING>
 *
 * Return Value:
 * [rank (the lower, the closer to being heard), code (see fnc_explain), signal (dBm, 0 for none),
 *  receiving channel as text] <ARRAY>
 *
 * Example:
 * [cursorObject, "ACRE_PRC152_ID_1", "ACRE_PRC152_ID_2"] call tre_sys_report_fnc_checkLink
 *
 * Public: No
 */

params ["_unit", "_txId", "_rxId"];

private _tx = [_txId, "getCurrentChannelData"] call EFUNC(sys_data,dataEvent);
private _channels = [_rxId] call EFUNC(sys_radio,getReceiveChannelData);
if (_channels isEqualTo []) exitWith { [90, "noChannel", 0, ""] };

// The receiver's channel this transmission belongs to
private _mode = HASH_GET(_tx,"mode");
private _frequency = HASH_GET(_tx,"frequencyTX");
private _rx = _channels select 0;
private _index = _channels findIf { HASH_GET(_x,"mode") == _mode && {HASH_GET(_x,"frequencyRX") == _frequency} };
if (_index >= 0) then { _rx = _channels select _index; };
private _text = [_rx, false] call FUNC(channelText);

// What the receive loop got: only filled while someone transmits to one of the player's radios
private _sources = [];
if (_unit in EGVAR(sys_core,keyedMicRadios)) then {
    EGVAR(sys_core,previousSortedParams) params ["_radios", "_allSources"];
    private _radioIndex = _radios find _rxId;
    if (_radioIndex >= 0) then { _sources = _allSources select _radioIndex; };
};
private _reached = _sources select { (_x select 1) == _txId };

if (_reached isEqualTo []) exitWith {
    if (_index < 0) exitWith {
        if (HASH_GET(_rx,"mode") != _mode) exitWith { [80, "mode", 0, _text] };
        [70, "frequency", 0, _text]
    };
    if (([_rxId, "getOnOffState"] call EFUNC(sys_data,dataEvent)) != 1) exitWith { [60, "off", 0, _text] };
    if (IS_MUTED(_unit) || {([_unit] call EFUNC(sys_core,radioBlockedReason)) != ""}) exitWith { [50, "senderBlocked", 0, _text] };
    if (([acre_player] call EFUNC(sys_core,radioBlockedReason)) == "underwater") exitWith { [50, "underwater", 0, _text] };
    [40, "notProcessed", 0, _text]
};

((_reached select 0) select 2) params ["", "_dbm"];
if (_dbm <= -992 && {_dbm > -1000}) exitWith { [30, "calculating", 0, _text] };
if (_rxId == ACRE_BROADCASTING_RADIOID && {!EGVAR(sys_core,fullDuplex)}) exitWith { [20, "busy", _dbm, _text] };

// A radio with several receivers keeps one list per receiver
private _keys = [_rxId];
for "_i" from 0 to ([_rxId] call EFUNC(sys_radio,receiverCount)) - 1 do {
    _keys pushBack format ["%1#rx%2", _rxId, _i];
};
private _heard = EGVAR(sys_core,fullDuplex) || {
    _keys findIf {
        (SCRATCH_GET_DEF(_x,"currentTransmissionRadioCache",[])) findIf { (_x select 1) == _txId } >= 0
    } >= 0
};
if (_heard) exitWith {
    private _volume = [_rxId, "getVolume"] call EFUNC(sys_data,dataEvent);
    if (_volume <= 0 || {EGVAR(sys_core,globalVolume) <= 0}) exitWith { [1, "volume", _dbm, _text] };
    [0, "heard", _dbm, _text]
};

private _different = {
    params ["_txKey", "_rxKey"];
    private _a = HASH_GET(_tx,_txKey);
    private _b = HASH_GET(_rx,_rxKey);
    !isNil "_a" && {!isNil "_b"} && {_a isNotEqualTo _b}
};
if (["modulation", "modulation"] call _different) exitWith { [15, "modulation", _dbm, _text] };
if (["encryption", "encryption"] call _different) exitWith { [14, "encryption", _dbm, _text] };
private _encryption = HASH_GET(_tx,"encryption");
if (!isNil "_encryption" && {_encryption isEqualTo 1}) then {
    if (["TEK", "TEK"] call _different || {["trafficRate", "trafficRate"] call _different}) exitWith { [13, "key", _dbm, _text] };
    [[2, "weak", _dbm, _text], [3, "interference", _dbm, _text]] select (count _sources > 1 && {EGVAR(sys_core,interference)})
} else {
    private _tone = HASH_GET(_rx,"CTCSSRx");
    if (!isNil "_tone" && {_tone isNotEqualTo 0} && {["CTCSSTx", "CTCSSRx"] call _different}) exitWith { [12, "tone", _dbm, _text] };
    [[2, "weak", _dbm, _text], [3, "interference", _dbm, _text]] select (count _sources > 1 && {EGVAR(sys_core,interference)})
}
