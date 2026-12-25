#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Move TeamSpeak 3 channel on main display load.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call tre_sys_io_fnc_missionDisplayLoad
 *
 * Public: No
 */

if (GVAR(serverStarted) && {isMultiplayer}) then {
    // Move TeamSpeak 3 channel on display 46 (main display) initialization
    call FUNC(ts3ChannelMove);
};

if (isMultiplayer) then {
    // By then, TRE has found a voice app that is already on a server
    [{call FUNC(openManpackInvite)}, [], 10] call CBA_fnc_waitAndExecute;
};
