// Resolve a copy against locally loaded providers. Keep the source draft intact.
params ["_draft","_issue","_fallback"];
private _kit = [_draft,_issue] call AFW_fnc_restoreIssue;
{
    private _slot = _kit # _x;
    if (_slot isNotEqualTo [] && {!isClass (configFile >> "CfgWeapons" >> (_slot # 0))}) then {_kit set [_x,_fallback # _x]};
} forEach [0,1,2,8];
{
    private _slot = _kit # _x;
    private _root = ["CfgWeapons","CfgVehicles"] select (_x == 5);
    if (_slot isNotEqualTo [] && {!isClass (configFile >> _root >> (_slot # 0))}) then {
        _kit set [_x,[_fallback # _x # 0,_slot # 1]];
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
if (_kit # 6 != "" && {!isClass (configFile >> "CfgWeapons" >> (_kit # 6))}) then {_kit set [6,_fallback # 6]};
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
_kit
