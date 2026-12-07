private _shift=AFW_state get "shift";
if ("actors" in _shift) then {[_shift,false,AFW_reliefObjects,AFW_reliefGroups] call AFW_fnc_campaignActors};
if ("actors" in _shift) then {
    {private _r=(_shift get "actors") getOrDefault [_x,[]];if (_r isNotEqualTo [] && {!isNull _y}) then {_r set [6,getUnitLoadout _y]}} forEach AFW_reliefObjects;
};
private _truck=AFW_shiftLocal getOrDefault ["truck",objNull];
if (!isNull _truck) then {
    _shift set ["position",getPosATL _truck];_shift set ["heading",getDir _truck];_shift set ["damage",damage _truck];
    _shift set ["mobile",canMove _truck];_shift set ["fuel",fuel _truck];
    private _hits=getAllHitPointsDamage _truck;
    if (count _hits==3) then {_shift set ["hits",[_hits # 0,_hits # 2]]};
    _shift set ["seated",(_shift get "enemy") select {objectParent (AFW_reliefObjects getOrDefault [_x,objNull])==_truck}];
};
private _book=AFW_state get "loanBook";
{
    private _quad=AFW_shiftLocal getOrDefault [_x,objNull];
    if (!isNull _quad) then {_y set ["position",getPosATL _quad];_y set ["heading",getDir _quad];_y set ["damage",damage _quad];_y set ["fuel",fuel _quad]};
} forEach _book;
private _anchor=AFW_shiftLocal getOrDefault ["balloonAnchor",objNull];
if (!isNull _anchor && {!alive _anchor}) then {(AFW_state get "balloon") set ["state","lost"]};
private _camera=AFW_shiftLocal getOrDefault ["camera",objNull];
if (!isNull _camera && {!alive _camera}) then {(AFW_state get "fieldKit") set ["state","broken"]};
