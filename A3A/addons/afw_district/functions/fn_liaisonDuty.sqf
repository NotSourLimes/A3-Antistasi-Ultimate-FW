params ["_run","_players","_team",["_shipment",""]];
if (!isServer || {isRemoteExecuted}) exitWith {};
private _linked = _shipment != "";
private _ticket = ["LR-SERVICE-01","district-freight"] select _linked;
private _orderKey = ["liaisonOrdered","freightOrdered"] select _linked;
private _duty=_run getOrDefault ["assignment",""];
if (!_linked && {_duty == ""}) exitWith {};
private _anchors=AFW_state get "anchors";
private _target=_anchors get (["yard","enquiryRoad"] select (_duty == "clinic transport"));
if (_linked) then {
    _target=AFW_priorityRoadStops getOrDefault [_shipment,[]];
    if (_target isEqualTo []) then {_run set ["freightRouteFailed",true];_run set ["freightReason","no surveyed receiving stop"]};
};
private _funded=_linked || {_duty == "clinic transport"};
private _pos=_run getOrDefault ["liaisonPos",+(_anchors get "stationRoad"),true];
private _ids=AFW_profile get "liaisonIds";
private _roster=AFW_state get "roster";
private _lead=AFW_objects getOrDefault [_ids # 0,objNull];
private _car=AFW_serviceObjects getOrDefault ["clinicCar",objNull];
if (!isNull _lead) then {_pos=getPosATL _lead; _run set ["liaisonPos",_pos]};
private _near=_players findIf {_x distance2D _pos < ([330,500] select (!isNull _lead))} >= 0;
if (!isNull _car && {_players findIf {_x distance2D _car<500}>=0}) then {_near=true};
private _moving=_team # 2 == _ticket;
if (!_moving && {_team # 2 != "" || {(AFW_state get "districtTurn") isNotEqualTo []}}) exitWith {};
if (!_near && {!isNull _lead}) then {
    if (_funded && {!isNull _car}) then {
        _run set ["clinicDisabled",!canMove _car];
        _run set ["clinicFuel",fuel _car];
        _run set ["clinicHeading",getDir _car];
        private _hits=getAllHitPointsDamage _car;
        if (count _hits==3) then {_run set ["clinicHits",[_hits # 0,_hits # 2]]};
        if (_linked && {_moving} && {driver _car!=_lead || {_ids findIf {vehicle (AFW_objects getOrDefault [_x,objNull])!=_car}>=0}}) then {_run set ["freightRouteFailed",true];_run set ["freightReason","crew separated from vehicle at simulation handover"]};
    };
    {
        private _unit=AFW_objects getOrDefault [_x,objNull];
        if (!isNull _unit) then {
            _roster set [_x,[alive _unit,getPosATL _unit,getDir _unit,damage _unit,1,"",getUnitLoadout _unit]];
            AFW_objects deleteAt _x; deleteVehicle _unit;
        };
    } forEach _ids;
    _lead=objNull;
    if (!isNull _car) then {
        _run set ["clinicPos",getPosATL _car]; _run set ["clinicDamage",damage _car];
        deleteVehicle _car; AFW_serviceObjects deleteAt "clinicCar"; _car=objNull;
    };
    AFW_serviceObjects deleteAt _orderKey;
};
if (!_moving && {_run getOrDefault ["dutyFinished",false]} && {!_near}) exitWith {};
if (_linked && {_near}) then {_run deleteAt "freightPath"; AFW_serviceObjects deleteAt "freightSearch"};
if (_near && {isNull _lead}) then {
    {
        if !(_x in _roster) then {_roster set [_x,[true,_pos getPos [2*_forEachIndex,0],0,0,1,"",[]]]} else {(_roster get _x) set [1,_pos getPos [2*_forEachIndex,0]]};
    } forEach _ids;
    call AFW_fnc_materialize;
    _lead=AFW_objects getOrDefault [_ids # 0,objNull];
};
if (_near && {_funded} && {isNull _car} && {(_run getOrDefault ["clinicDamage",0]) < 1}) then {
    _car=createVehicle ["C_Offroad_01_F",_run getOrDefault ["clinicPos",_pos],[],0,"NONE"];
    _car setVariable ["AFW_actorId","LR-CLINIC-01",true]; _car setPlateNumber "LR CL01"; _car lock 2;
    _car addEventHandler ["Hit",{
        params ["_vehicle","_source","_damage","_instigator"];
        if (isNull _instigator || {side group _instigator != teamPlayer}) exitWith {};
        private _toma=AFW_objects getOrDefault [(AFW_profile get "streetIds") # 1,objNull];
        private _range=[65,20] select (sunOrMoon < 0.3);
        if (!alive _toma || {fog >= 0.65} || {_toma distance2D _instigator > _range} || {_toma distance2D _vehicle > _range} ||
            {([_toma,"VIEW",_vehicle] checkVisibility [eyePos _toma,aimPos _vehicle]) < 0.45} ||
            {([_toma,"VIEW",_instigator] checkVisibility [eyePos _toma,eyePos _instigator]) < 0.45}) exitWith {};
        private _run=AFW_state get "serviceRun";
        if (count _run==0) then {_run=(AFW_state get "priorities") getOrDefault ["motorPool",createHashMap]};
        if (_run getOrDefault ["shopWithdrawn",false]) exitWith {};
        _run set ["shopWithdrawn",true];
        _run set ["shopNote",format ["Toma Ratu, Momea %1:%2. I saw your team hit the clinic transport. You will get no more road sightings from my shop.",date # 3,date # 4]];
    }];
    _car setDir (_run getOrDefault ["clinicHeading",0]);
    _car setFuel (_run getOrDefault ["clinicFuel",1]);
    _car setDamage (_run getOrDefault ["clinicDamage",0]);
    private _hits=_run getOrDefault ["clinicHits",[[],[]]];
    {_car setHitPointDamage [_x,(_hits # 1) # _forEachIndex]} forEach (_hits # 0); AFW_serviceObjects set ["clinicCar",_car];
};
if (!_moving) exitWith {};
private _failed = _ids findIf {
    private _entry = _roster getOrDefault [_x,[]];
    private _person = AFW_objects getOrDefault [_x,objNull];
    (!isNull _person && {!alive _person || {damage _person >= 0.85}}) || {_entry isNotEqualTo [] && {!(_entry # 0) || {_entry # 3 >= 0.85}}}
} >= 0 || {_funded && {_run getOrDefault ["clinicDamage",0] >= 1 || {_run getOrDefault ["clinicDisabled",false]}}};

if (_linked && {_run getOrDefault ["freightRouteFailed",false] || {_run getOrDefault ["clinicFuel",1]<=0}}) then {_failed=true};
if (!isNull _lead) then {
    _failed=_failed || {!alive _lead} || {_funded && {!canMove _car}};
    if (!_failed && {!(AFW_serviceObjects getOrDefault [_orderKey,false])}) then {
        {
            private _unit=AFW_objects getOrDefault [_x,objNull];
            if (!alive _unit) then {continue};
            if (_funded) then {
                if (_forEachIndex==0) then {_unit assignAsDriver _car} else {_unit assignAsCargo _car};
                if (_unit distance _car <= 15) then {
                    if (_forEachIndex==0) then {_unit moveInDriver _car} else {_unit moveInCargo _car};
                } else {[_unit] orderGetIn true};
            };
            _unit stop false; _unit doMove _target;
        } forEach _ids;
        (group _lead) move _target;
        AFW_serviceObjects set [_orderKey,true];
    };
} else {
    if (!_failed && {!_near}) then {
        if (_linked) then {
            _pos=[_run,_pos,_target] call AFW_fnc_priorityRoad;
            _failed=_run getOrDefault ["freightRouteFailed",false];
        } else {_pos=_pos getPos [([3,9] select _funded) min (_pos distance2D _target),_pos getDir _target]};
    };
    _run set ["liaisonPos",_pos];
    if (_funded) then {_run set ["clinicPos",_pos]};
};
if (_linked && {!isNull _car}) then {
    private _prev=_run getOrDefault ["motorSample",getPosATL _car,true];
    private _still=if (_car distance2D _prev<3) then {(_run getOrDefault ["motorStill",0])+1} else {0};
    if (_still==0) then {_run set ["motorSample",getPosATL _car]};
    _run set ["motorStill",_still];
    if (_still>=120) then {_failed=true};
};
private _arrived = !_failed && {_pos distance2D _target < 32} && {!_funded || {isNull _car && {!_near}} || {!isNull _car && {_car distance2D _target < 32} && {driver _car == _lead} && {_ids findIf {vehicle (AFW_objects getOrDefault [_x,objNull]) != _car} < 0}}};
if (_linked) exitWith {
    if (_failed || {_arrived}) then {
        private _p=AFW_state get "priorities";
        _team set [2,""];
        if (!isNull _lead && {_failed}) then {doStop _lead};
        AFW_serviceObjects deleteAt _orderKey;
        AFW_serviceObjects deleteAt "freightSearch";
        _run deleteAt "freightPath";
        _p set ["motor",["arrived","interrupted"] select _failed];
        if (!_failed) then {_p set [_shipment,"received"]} else {
            diag_log format ["[AFW] Freight interruption | %1 | stop %2 | last %3 | driver %4 | live %5 | reason %6",
                _ids,_target,_pos,if (isNull _car) then {"offscreen"} else {str driver _car},!isNull _lead,_run getOrDefault ["freightReason","crew, vehicle or fuel unavailable"]];
        };
        diag_log format ["[AFW] District freight | LR CL01 | %1 | %2 | %3 | ATL %4",_ids,_shipment,_p get "motor",_pos];
        _p set ["dispatchNote",format ["%1 · Sela Manu, motor pool: %2", [daytime,"HH:MM"] call BIS_fnc_timeToString,
            if (_failed) then {"LR CL01 missed its delivery. Collect the reserve load in person."} else {format ["LR CL01 checked in at %1. Lantern Liaison is released.",["Nasua workshop","Ouméré clinic"] select (_shipment=="clinic")]}]];
    };
};
if (_failed || {_arrived}) then {
    if (!_failed) then {
        private _town=((((AFW_state get "campaign") get "districts") get "north") get "towns") get (["nasua","momea"] select _funded);
        _town set ["service",_duty];
    };
    _team set [2,""];
    _run set ["dutyFinished",true];
    _run set ["assignmentNote",format ["Sela Manu: %1 %2.",_duty,["completed. Our team is available again","interrupted on the road"] select _failed]];
};
