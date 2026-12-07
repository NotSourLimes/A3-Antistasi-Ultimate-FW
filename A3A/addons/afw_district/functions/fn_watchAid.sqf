// Server-local reservation and explicit handover. An absent PMC cannot complete a journey.
params ["_action","_actor","_target",["_visitors",[]]];
if (!isServer || {isRemoteExecuted}) exitWith {""};
private _s=AFW_state get "shift";
private _ticket=_s getOrDefault ["ticket","LR-RELIEF-01"];
private _members=_s getOrDefault ["actors",createHashMap];
private _aid=_s getOrDefault ["watchAid",createHashMap];
private _stage=_aid getOrDefault ["stage",""];
private _id=_aid getOrDefault ["id",""];
private _unit=AFW_reliefObjects getOrDefault [_id,objNull];
private _clerk=AFW_overdueObjects getOrDefault ["clerk",objNull];
private _identity={params ["_person"];private _key=getPlayerUID _person;if (_key=="") then {_key=netId _person};_key};
private _atDesk={alive _clerk && {lifeState _clerk!="INCAPACITATED"} && {alive _unit} && {_unit distance _clerk<10}};
if (_action=="tick") exitWith {
    private _record=_members getOrDefault [_id,[]];
    if (_stage in ["walking","desk"] && {_record isEqualTo [] || {!(_record # 5)}}) exitWith {_aid set ["stage","lost"]};
    if (_stage=="desk") exitWith {
        private _left=(_aid get "rest")-1;_aid set ["rest",_left];
        if (_left<=0) then {_aid set ["stage","released"]};
    };
    if (_stage!="walking") exitWith {};
    private _near=_visitors findIf {([_x] call _identity)==_aid get "helper" && {alive _unit} && {_x distance _unit<40} && {isNull objectParent _x}};
    if (_near<0 || {!alive _clerk}) exitWith {
        _aid set ["absence",(_aid getOrDefault ["absence",0])+1];
        if (alive _unit && {local _unit}) then {doStop _unit;_unit setVariable ["AFW_escortMoving",false]};
        if (_aid get "absence">=45) then {_aid set ["stage","abandoned"];if (!isNull _unit) then {_unit setVariable ["AFW_shiftOrder",[]]}};
    };
    _aid set ["absence",0];
    if (local _unit && {!(_unit getVariable ["AFW_escortGroup",false])}) then {
        private _group=createGroup [teamPlayer,true];[_unit] joinSilent _group;
        AFW_reliefGroups set ["walking",_group];_unit setVariable ["AFW_escortGroup",true];
        _group setCombatMode "GREEN";_unit forceWalk true;
    };
    if (local _unit && {_unit distance _clerk>6} && {unitReady _unit || {!(_unit getVariable ["AFW_escortMoving",false])}}) then {
        _unit setVariable ["AFW_escortMoving",true];_unit doMove (getPosATL _clerk)
    };
};
if (!alive _actor || {!isNull objectParent _actor} || {isNull _target} || {_actor distance _target>7}) exitWith {"Approach on foot."};
if (_action=="watchHelp") exitWith {
    _id=_target getVariable ["AFW_campaignActor",""];
    if (_stage=="walking" && {_id==_aid get "id"} && {_target==AFW_reliefObjects getOrDefault [_id,objNull]} && {alive _target}) exitWith {
        private _uid=[_actor] call _identity;
        if (_uid!=_aid get "helper" && {allPlayers findIf {alive _x && {([_x] call _identity)==_aid get "helper"}}<0}) then {_aid set ["helper",_uid];_aid set ["absence",0]};
        "The walk to Ema's desk is already in progress."
    };
    if (!(_s getOrDefault ["contactStarted",false]) || {!(_id in (_s getOrDefault ["allies",[]]))} || {AFW_reliefObjects getOrDefault [_id,objNull]!=_target} || {!alive _target} || {!local _target} || {!canMove _target} || {damage _target<0.46} || {lifeState _target=="INCAPACITATED"} || {!(_stage in ["","abandoned"])} || {!alive _clerk}) exitWith {"No walking escort is available here."};
    _aid=createHashMapFromArray [["id",_id],["stage","walking"],["helper",[_actor] call _identity],["absence",0]];
    _s set ["watchAid",_aid];_target setVariable ["AFW_shiftOrder",[]];
    _target doMove (getPosATL _clerk);
    diag_log format ["[AFW] Watch escort %1 | %2 | accepted %3 injury %4",_ticket,_id,date,damage _target];
    format ["%1: Stay with me to Ema Viri's workshop desk, grid %2. Tell her when we're both there.",name _target,mapGridPosition _clerk]
};
if (_action=="watchReceive") exitWith {
    if (_stage!="walking" || {_target!=_clerk} || {([_actor] call _identity)!=_aid get "helper"} || {!(call _atDesk)} || {!local _unit}) exitWith {"Ema needs the escort and the walking casualty together at her desk."};
    // Use one actual carried dressing. Keep the real wound if supplies ran out or it worsened.
    private _dressed="FirstAidKit" in (items _unit) && {damage _unit>=0.46 && {damage _unit<0.75}};
    if (_dressed) then {_unit removeItem "FirstAidKit";_unit setDamage 0.40};
    doStop _unit;private _r=_members get _id;_r set [4,damage _unit];_r set [6,getUnitLoadout _unit];
    _aid set ["stage","desk"];_aid set ["rest",90];
    private _msg=format ["%1 came in on foot with the PMC. %2",name _unit,["No dressing issued. I'll record the injury.","One of their dressings used. They're staying here for a rest."] select _dressed];
    ["desk/"+_ticket,"Ema Viri",getPosATL _clerk,_msg] call AFW_fnc_fieldIntel;
    diag_log format ["[AFW] Watch escort %1 | %2 | received %3 | damage %4 | dressing %5",_ticket,_id,date,damage _unit,_dressed];
    _msg
};
""
