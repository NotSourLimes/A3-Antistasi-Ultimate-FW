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
        private _kit = [_record # 2,AFW_fieldIssue] call AFW_fnc_restoreIssue;
        {
            private _slot = _kit # _x;
            if (_slot isNotEqualTo [] && {!isClass (configFile >> "CfgWeapons" >> (_slot # 0))}) then {_kit set [_x,AFW_fittingIssue # _x]};
        } forEach [0,1,2,8];
        {
            private _slot = _kit # _x;
            private _root = ["CfgWeapons","CfgVehicles"] select (_x == 5);
            if (_slot isNotEqualTo [] && {!isClass (configFile >> _root >> (_slot # 0))}) then {
                _kit set [_x,[AFW_fittingIssue # _x # 0,_slot # 1]];
            };
        } forEach [3,4,5];
        if (_kit # 6 != "" && {!isClass (configFile >> "CfgWeapons" >> (_kit # 6))}) then {_kit set [6,AFW_fittingIssue # 6]};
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
        diag_log text ("[AFW PMC DRAFT] " + str _saved);
        private _label = {params ["_item","_empty"];if (_item == "") exitWith {_empty};getText (configFile >> "CfgWeapons" >> _item >> "displayName")};
        hint format ["Saved %1\n%2 · %3\n%4",_name,[primaryWeapon player,"No rifle"] call _label,
            [(primaryWeaponItems player) param [2,""],"No optic"] call _label,[headgear player,"No helmet"] call _label];
    };
    case "inspect": {
        [] spawn {
            if (missionNamespace getVariable ["AFW_inspecting",false]) exitWith {};
            AFW_inspecting = true;
            private _camera = "camera" camCreate getPosATL player;
            _camera cameraEffect ["internal","back"];
            showCinemaBorder false;
            {
                private _focus = (player selectionPosition "pelvis") vectorAdd [0.16,-0.05,0];
                _camera camSetPos (player modelToWorld (_focus vectorAdd _x));
                _camera camSetTarget (player modelToWorld _focus);
                _camera camSetFov 0.58;
                _camera camCommit 0;
                uiSleep 3;
            } forEach [[1.05,0.02,0.02],[0.78,-0.8,0.17]];
            _camera cameraEffect ["terminate","back"];
            camDestroy _camera;
            player switchCamera "EXTERNAL";
            AFW_inspecting = false;
        };
    };
};
