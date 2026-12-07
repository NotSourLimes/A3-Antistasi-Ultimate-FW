// Real bodies near their saved positions; a single representation for each named participant.
params ["_s","_visitors"];
private _phase=_s get "phase";
private _pos=_s get "position";
private _dest=_s get "destination";
private _members=_s get "actors";
private _truck=AFW_shiftLocal getOrDefault ["truck",objNull];
private _within={params ["_place","_range"];_visitors findIf {_x distance2D _place<_range}>=0};
private _nearTruck=[_pos,[370,550] select (!isNull _truck)] call _within;
if (!_nearTruck && {!isNull _truck} && {crew _truck findIf {isPlayer _x}<0}) then {
    call AFW_fnc_fieldSnapshot;
    {private _u=AFW_reliefObjects getOrDefault [_x,objNull];if (!isNull _u && {objectParent _u==_truck}) then {deleteVehicle _u;AFW_reliefObjects deleteAt _x}} forEach (_s get "enemy");
    _s deleteAt "freightPath";AFW_shiftLocal deleteAt "freightSearch";
    deleteVehicle _truck;AFW_shiftLocal deleteAt "truck";_truck=objNull;
};
if (_nearTruck && {isNull _truck}) then {
    _truck=createVehicle ["B_Truck_01_transport_F",_pos,[],0,"NONE"];
    _truck setDir (_s get "heading");_truck setDamage (_s get "damage");_truck setFuel (_s get "fuel");
    private _hits=_s getOrDefault ["hits",[[],[]]];
    {_truck setHitPointDamage [_x,(_hits # 1) # _forEachIndex]} forEach (_hits # 0);
    _truck lock 2;_truck setPlateNumber "LR 17";_truck setVariable ["AFW_actorId","LR-RELIEF-01",true];AFW_shiftLocal set ["truck",_truck];
};
private _build=createHashMap;
{
    private _id=_x;private _rec=_y;private _obj=AFW_reliefObjects getOrDefault [_id,objNull];
    private _near=[_rec # 2,[370,550] select (!isNull _obj)] call _within;
    if (_near && {_rec # 5}) then {_build set [_id,_rec]};
    if (!_near && {!isNull _obj}) then {
        _rec set [6,getUnitLoadout _obj];
        _rec set [2,getPosATL _obj];_rec set [3,getDir _obj];_rec set [4,damage _obj];_rec set [5,alive _obj];
        deleteVehicle _obj;AFW_reliefObjects deleteAt _id;
    };
} forEach _members;
{
    _x params ["_id","_body"];if (_phase=="outbound" && {_id in (_s get "seated")} && {!(_id in AFW_reliefObjects)} && {!isNull _truck}) then {
        private _spawn=+_body;_spawn set [2,_pos getPos [9+_forEachIndex,90]];_build set [_id,_spawn];
    };
} forEach ((keys _build) apply {[_x,_build get _x]});
{
    private _u=AFW_objects getOrDefault [_x,objNull];
    if (!isNull _u && {_x in _build}) then {
        AFW_objects deleteAt _x;AFW_reliefObjects set [_x,_u];AFW_reliefGroups set ["ally",group _u];
    };
} forEach (_s get "allies");
private _new=(keys _build) select {!(_x in AFW_reliefObjects)};
[createHashMapFromArray [["actors",_build]],true,AFW_reliefObjects,AFW_reliefGroups] call AFW_fnc_campaignActors;
{
    private _u=AFW_reliefObjects get _x;
    if (isNull _u) then {continue};
    private _record=_members get _x;
    if (count _record>6) then {_u setUnitLoadout (_record # 6)};
    if (_x in (_s get "allies")) then {_u setName ((AFW_specs get _x) # 5)};
    if (_phase=="outbound" && {_x in (_s get "seated")} && {!isNull _truck}) then {
        if (isNull driver _truck) then {_u assignAsDriver _truck;_u moveInDriver _truck} else {_u assignAsCargo _truck;_u moveInCargo _truck};
    };
} forEach _new;
if (_phase=="outbound" && {!isNull _truck} && {isNull driver _truck} && {canMove _truck}) then {
    private _i=(_s get "enemy") findIf {private _u=AFW_reliefObjects getOrDefault [_x,objNull];alive _u && {damage _u<0.46} && {_u distance _truck<12}};
    if (_i>=0) then {private _u=AFW_reliefObjects get ((_s get "enemy") # _i);_u assignAsDriver _truck;[_u] orderGetIn true};
};
{
    private _unit=_y;
    if (!alive _unit || {!local _unit}) then {continue};
    private _ally=_x in (_s get "allies");
    private _aid=_s getOrDefault ["watchAid",createHashMap];
    if (_ally && {_aid getOrDefault ["id",""]==_x} && {_aid get "stage" in ["walking","desk","released"]}) then {continue};
    private _goal=if (_ally) then {_dest getPos [28,210]} else {_dest};
    if (_phase=="return") then {_goal=if (_x in (_s get "returning")) then {_s get "origin"} else {_dest}};
    if (_phase=="patrol") then {_goal=_s get "patrolStop"};
    if (_phase!="outbound" && {!isNull objectParent _unit}) then {unassignVehicle _unit;[_unit] orderGetIn false;moveOut _unit};
    if (_ally && {_s getOrDefault ["watchReturning",false]}) then {_goal=(AFW_state get "anchors") get "refuge"};
    private _order=[_phase,_goal];
    if ((_unit getVariable ["AFW_shiftOrder",[]]) isNotEqualTo _order) then {
        _unit setVariable ["AFW_shiftOrder",_order];_unit doMove _goal;
        if (_phase=="outbound" && {!isNull _truck} && {driver _truck==_unit}) then {
            (group _unit) selectLeader _unit;_truck limitSpeed 40;_truck forceFollowRoad true;_unit doMove _goal;
        };
        if (_unit==leader group _unit) then {(group _unit) move _goal};
    };
} forEach AFW_reliefObjects;
call AFW_fnc_fieldSnapshot;
