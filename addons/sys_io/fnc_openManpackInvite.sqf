#include "script_component.hpp"
/*
 * Author: Zsombi
 * Lets Manpack ask the player whether to join this game server's voice server, unless TRE is connected to a voice app
 * already. Does nothing when the server has no invite or the player does not want to be asked.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * What happened: "opened", "invalid", "missing", "busy", or "" when there was nothing to do <STRING>
 *
 * Example:
 * [] call tre_sys_io_fnc_openManpackInvite
 *
 * Public: No
 */

if (GVAR(pipeCode) == "1" || {!EGVAR(sys_core,manpackInviteOpen)} || {EGVAR(sys_core,manpackInvite) == ""}) exitWith {""};

private _result = ("tre_arma" callExtension ["openInvite", [EGVAR(sys_core,manpackInvite)]]) select 0;
// Without the link, which has the password in it
INFO_1("Invite to the voice server: %1",_result);

switch (_result) do {
    case "opened": {[[localize LSTRING(manpackInviteOpened), 1.5]] call CBA_fnc_notify};
    case "missing": {[[localize LSTRING(manpackMissing), 1.5]] call CBA_fnc_notify};
    case "invalid": {WARNING("The Manpack invite link in this server's settings is not complete. Copy it again in Manpack.")};
};

_result
