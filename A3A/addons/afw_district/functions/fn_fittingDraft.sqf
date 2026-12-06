// Only the listen host in the disposable fitting scenario owns the preview and profile.
params ["_command"];
if (isRemoteExecuted || {!hasInterface} || {!isServer} || {isNil "AFW_fittingCrate"} ||
    {isNull AFW_fittingCrate} || {count allPlayers > 1} || {player distance AFW_fittingCrate > 5}) exitWith {};
private _key = "AFW_PMC_draft_v1";
private _record = profileNamespace getVariable [_key,[]];
private _name = if (profileName == "AFW-Fitting") then {"PMC Field Draft"} else {profileName + " - PMC draft"};
switch (_command) do {
    case "open": {["Open",true] spawn BIS_fnc_arsenal};
    case "restore": {
        if (count _record != 3 || {count (_record # 2) != 10}) exitWith {player setUnitLoadout AFW_fittingIssue};
        private _kit = [_record # 2,AFW_fieldIssue,AFW_fittingIssue] call AFW_fnc_resolveDraft;
        player setUnitLoadout _kit;
        AFW_fittingReduced = (getUnitLoadout player) isNotEqualTo (_record # 2);
        if (AFW_fittingReduced) then {systemChat "Some equipment is unavailable. The original draft is retained."};
        diag_log text format ["[AFW FIT] Reopened %1 exact %2",_record # 1,!AFW_fittingReduced];
    };
    case "save": {
        private _kit = getUnitLoadout player;
        if (missionNamespace getVariable ["AFW_fittingReduced",false]) exitWith {
            hint "Reopen the fitting room with your saved equipment providers before replacing this draft. Your original is safe.";
        };
        private _saved = [1,_name,_kit];
        profileNamespace setVariable [_key,_saved];
        saveProfileNamespace;
        // RPT lines are bounded. Only publish the receipt after every data chunk.
        private _data = str _saved;
        private _chunks = ceil (count _data / 480);
        diag_log text "[AFW PMC BEGIN]";
        for "_i" from 0 to (_chunks - 1) do {
            diag_log text ("[AFW PMC DATA] " + (_data select [_i * 480,480]));
        };
        diag_log text format ["[AFW PMC SAVED] %1",_chunks];
        private _label = {params ["_item","_empty"];if (_item == "") exitWith {_empty};getText (configFile >> "CfgWeapons" >> _item >> "displayName")};
        hint format ["Saved %1\n%2 · %3\n%4",_name,[primaryWeapon player,"No rifle"] call _label,
            [(primaryWeaponItems player) param [2,""],"No optic"] call _label,[headgear player,"No helmet"] call _label];
    };
};
