#include "\x\a3a\addons\core\script_component.hpp"
#include "\x\a3a\addons\core\Includes\cba_events.hpp"

// Run before Ultimate reads the campaign. A missing record is only valid on a new slot.
if (!isServer || {isRemoteExecuted}) exitWith {};
AFW_startError = "";
// Ultimate creates its city markers from the display names in CfgWorlds.
AFW_profile = [worldName] call AFW_fnc_terrainProfile;
AFW_towns = AFW_profile getOrDefault ["towns", []];
AFW_stockExcluded = (AFW_profile getOrDefault ["campaignDistricts",[]]) apply {_x # 3};
if (AFW_towns isEqualTo [] || {(AFW_towns - citiesX) isNotEqualTo []}) exitWith {
    AFW_startError = "Future Warfare requires a terrain profile and all three of its district town markers.";
};

[CBA_EVENT_SERVER_GAME_LOAD, {
    params ["_plugins"];
    AFW_loaded = _plugins getOrDefault ["AFW_district", []];
    diag_log format ["[AFW] Restore payload | campaign %1 | type %2", A3A_saveTarget param [1, ""], typeName AFW_loaded];
}] call A3A_fnc_addEventHandler;

[CBA_EVENT_SERVER_GAME_SAVE, {
    params ["_plugins"];
    // Snapshot actor state and clone the record before Ultimate's save yields.
    isNil {
        AFW_state set ["saveSerial", (AFW_state get "saveSerial") + 1];
        private _snapshot = call AFW_fnc_checkpoint;
        _plugins set ["AFW_district", _snapshot];
        ["requested", A3A_saveTarget # 1, _snapshot] call AFW_fnc_logCheckpoint;
        "AFW campaign save started. Wait for the checkpoint confirmation before exiting." remoteExecCall ["systemChat", 0];
    };
}] call A3A_fnc_addEventHandler;

[CBA_EVENT_SERVER_GAME_SAVED, {
    params ["_missionNamespace", "_serverId", "_campaignId"];
    private _store = [profileNamespace, missionProfileNamespace] select _missionNamespace;
    private _saved = _store getVariable ["A3A_saveData_" + _campaignId, createHashMap];
    private _snapshot = (_saved getOrDefault ["saveDataPlugins", createHashMap]) getOrDefault ["AFW_district", createHashMap];
    if (_snapshot getOrDefault ["saveSerial", -1] != (AFW_state get "saveSerial")) exitWith {
        diag_log format ["[AFW] Save verification failed for %1.", _campaignId];
        "AFW could not confirm the campaign checkpoint. Keep this session open." remoteExecCall ["systemChat", 0];
    };
    ["saved", _campaignId, _snapshot] call AFW_fnc_logCheckpoint;
    ["saved", _snapshot, _campaignId] call AFW_fnc_logNasua;
    (format ["AFW checkpoint %1 written. Safe to exit.", _snapshot get "saveSerial"]) remoteExecCall ["systemChat", 0];
}] call A3A_fnc_addEventHandler;
