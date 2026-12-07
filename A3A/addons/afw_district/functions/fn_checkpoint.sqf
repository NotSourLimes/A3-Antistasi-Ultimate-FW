// The stored record owns the identities. No live object, group or client identifier is saved.
if (!isServer) exitWith { createHashMap };

if (!isNil "AFW_serviceObjects") then { call AFW_fnc_serviceCheckpoint };
if (!isNil "AFW_overdueObjects") then {call AFW_fnc_overdueSnapshot};
private _roster = AFW_state get "roster";
private _car = AFW_objects getOrDefault [AFW_profile get "carId", objNull];
{
    if (_x == (AFW_profile get "transportId") && {!(AFW_state get "transportDelivered")}) then { continue };
    private _actor = AFW_objects get _x;
    if (isNull _actor) then {
        private _old = _roster get _x;
        _roster set [_x, [false, _old # 1, _old # 2, 1, 0, "", []]];
        continue
    };
    if !((_roster get _x) # 0) then { continue };
    if (_x==AFW_profile get "transportId") then {
        AFW_state set ["supplierCargo",[_actor] call HALs_store_fnc_getContainerCargo];
        private _hits=getAllHitPointsDamage _actor;
        if (count _hits==3) then {AFW_state set ["supplierHits",[_hits # 0,_hits # 2]]};
    };
    private _isMan = _actor isKindOf "Man";
    private _pos = getPosATL _actor;
    // Vehicles can be parked on elevated surfaces. Only ground walking actors on restore.
    if (_isMan) then { _pos set [2, 0] };
    if (_pos # 0 <= 0 || {_pos # 1 <= 0} || {_pos # 0 >= worldSize} || {_pos # 1 >= worldSize}) then {
        _pos = (_roster get _x) # 1;
    };
    private _fuel = if (_isMan) then {1} else {fuel _actor};
    private _loadout = if (_isMan) then {getUnitLoadout _actor} else {[]};
    private _seat = "";
    if (!isNull _car && {objectParent _actor == _car}) then {
        _seat = ["cargo", "driver"] select (_actor == driver _car);
    };
    _roster set [_x, [alive _actor, _pos, getDir _actor, damage _actor, _fuel, _seat, _loadout]];
} forEach (keys AFW_objects);

if (!isNil "AFW_campaignObjects") then { call AFW_fnc_campaignCheckpoint };
AFW_state call AFW_fnc_cloneSave
