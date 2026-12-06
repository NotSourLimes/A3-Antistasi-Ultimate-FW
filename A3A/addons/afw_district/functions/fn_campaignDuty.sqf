// Keep one reservation per named team and one assignment per roster entry.
params ["_operation","_kind",["_limit",0],["_objects",AFW_campaignObjects]];
private _campaign = AFW_state get "campaign";
private _districtId = _operation get "district";
private _id = _operation get "id";
private _district = (_campaign get "districts") get _districtId;
private _post = _district get "post";
private _members = _operation getOrDefault ["enemy",[]];
if (_kind == "reserve") exitWith {
    if (_district get "status" != "operating" || {_members isNotEqualTo []}) exitWith { [] };
    private _duty = _operation getOrDefault ["enemyDuty",""];
    private _eligible = (keys _post) select {
        private _entry = _post get _x;
        _entry # 0 == "fit" && {_entry # 2 == _duty}
    };
    _eligible sort true;
    if (count _eligible < 2) exitWith { [] };
    _members = _eligible select [0,_limit];
    { (_post get _x) set [2,_id] } forEach _members;
    _operation set ["enemy",_members];
    [_districtId,_id,"available","assigned",_members] call AFW_fnc_campaignLog;
    _members
};
{
    private _entry = _post get _x;
    if (isNil "_entry" || {_entry # 2 != _id}) then { continue };
    private _state = (_operation get "actors") get _x;
    private _unit = _objects getOrDefault [_x,objNull];
    private _alive = if (isNull _unit) then {_state # 5} else {alive _unit};
    private _damage = if (isNull _unit) then {_state # 4} else {damage _unit};
    if (!_alive) then { _entry set [0,"lost"] };
    if (_alive && {_damage >= 0.46}) then { _entry set [0,"recovering"]; _entry set [1,2] };
    _entry set [2,["","hall watch"] select (_kind == "hall lost" && {_entry # 0 == "fit"})];
    [_districtId,_x,_id,_entry # 0,_entry # 2] call AFW_fnc_campaignLog;
} forEach _members;
[]
