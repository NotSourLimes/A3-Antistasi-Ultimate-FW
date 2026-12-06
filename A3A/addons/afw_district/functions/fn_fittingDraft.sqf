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
        {
            private _gun = _kit # _x;
            if (_gun isEqualTo []) then {continue};
            {
                if (_gun # _x != "" && {!isClass (configFile >> "CfgWeapons" >> (_gun # _x))}) then {_gun set [_x,""]};
            } forEach [1,2,3,6];
            {
                private _mag = _gun # _x;
                if (_mag isNotEqualTo [] && {!isClass (configFile >> "CfgMagazines" >> (_mag # 0))}) then {
                    private _available = compatibleMagazines (_gun # 0);
                    if (_x == 4 && {_available isNotEqualTo []}) then {
                        private _replacement = _available # 0;
                        _gun set [4,[_replacement,(_mag # 1) min getNumber (configFile >> "CfgMagazines" >> _replacement >> "count")]];
                    } else {_gun set [_x,[]]};
                };
            } forEach [4,5];
        } forEach [0,1,2];
        if (_kit # 6 != "" && {!isClass (configFile >> "CfgWeapons" >> (_kit # 6))}) then {_kit set [6,AFW_fittingIssue # 6]};
        if (_kit # 7 != "" && {!isClass (configFile >> "CfgGlasses" >> (_kit # 7))}) then {_kit set [7,""]};
        {
            private _container = _kit # _x;
            if (_container isEqualTo []) then {continue};
            _container set [1,(_container # 1) select {
                private _type = _x # 0;
                if (_type isEqualType []) then {_type = _type # 0};
                ["CfgWeapons","CfgMagazines","CfgVehicles","CfgGlasses"] findIf {isClass (configFile >> _x >> _type)} >= 0
            }];
        } forEach [3,4,5];
        _kit set [9,(_kit # 9) apply {if (_x == "" || {isClass (configFile >> "CfgWeapons" >> _x)}) then {_x} else {""}}];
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
    case "inspect": {
        [] spawn {
            if (missionNamespace getVariable ["AFW_inspecting",false]) exitWith {};
            AFW_inspecting = true;
            if (backpack player == "WR_Belt_Bison_v1") then {
                systemChat "Bison fit check: LBT6094 MC carrier with the black JCA P320 or vanilla P07. Select your rifle to stow the pistol.";
            };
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
