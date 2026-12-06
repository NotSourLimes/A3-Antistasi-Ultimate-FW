// Resolve semantic stops once from the local terrain profile.
params ["_roles","_anchors","_districts"];
if (count _roles != 4) exitWith {createHashMap};
private _sites = createHashMap;
{
    _y params ["_district","_key"];
    private _bindings = _anchors;
    if (_district != "") then {
        private _index = _districts findIf {_x # 0 == _district};
        _bindings = if (_index < 0) then {createHashMap} else {_districts # _index # 5};
    };
    private _pos = _bindings getOrDefault [_key,[]];
    if (count _pos == 3 && {_pos # 0 > 0} && {_pos # 1 > 0} && {!surfaceIsWater _pos}) then {_sites set [_x,+_pos]};
} forEach _roles;
if (count _sites != 4 || {count ((values _sites) arrayIntersect (values _sites)) != 4}) exitWith {createHashMap};
_sites
