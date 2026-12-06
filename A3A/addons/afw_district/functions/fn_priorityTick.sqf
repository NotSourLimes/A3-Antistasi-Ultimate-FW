// This duty shares the district's one-second, server-owned work loop and its vehicle.
params ["_players"];
if (!isServer || {isRemoteExecuted} || {_players isEqualTo []} || {count AFW_prioritySites != 4}) exitWith {};
private _p=AFW_state get "priorities";
if (count _p==0) then {
    { _p set _x } forEach [["choice",""],["wait",0],["yard","waiting"],["clinic","waiting"],["field",""],["leg",""],["motor","idle"],["destination",""],
        ["dispatchNote","Sela Manu, motor pool: Nasua needs workshop spares. Ouméré needs reserve fuel. We have one van."]];
};
if (_p get "choice"=="") exitWith {
    _p set ["wait",(_p get "wait")+1];
    if (_p get "wait">=300) then {["auto"] call AFW_fnc_priorityRequest};
};
private _campaign=AFW_state get "campaign";
private _team=(_campaign get "teams") get "Lantern Liaison";
private _run=AFW_state get "serviceRun";
if (count _run==0) then {_run=_p getOrDefault ["motorPool",createHashMapFromArray [["assignment",""]],true]};
private _dest=_p get "destination";
private _road=AFW_state getOrDefault ["roadDuty",createHashMap];
private _held=_dest=="yard" && {_road getOrDefault ["control",""]=="held"};
if (_held && {_p get "motor"=="queued"} && {!(_road get "booking")}) then {_road set ["booking",true]};
if (_p get "motor"=="queued" && {_road getOrDefault ["booking",false]} && {_p get "yard"=="received"}) then {_p set ["motor","covered"]};
if (_p get "motor"=="queued" && {!_held}) then {
    if (_team # 0=="" && {_team # 2==""} && {AFW_state get "districtTurn" isEqualTo []}) then {
        _team set [2,"district-freight"]; _p set ["motor","travelling"];
        diag_log format ["[AFW] District reservation | Lantern Liaison | LR CL01 | %1",_dest];
        _p set ["dispatchNote",format ["%1 · Sela Manu: Koa and I have LR CL01 for %2. We are free when the load is signed in.",[daytime,"HH:MM"] call BIS_fnc_timeToString,["Nasua workshop spares","Ouméré clinic fuel"] select (_dest=="clinic")]];
    } else {
        if ((_p getOrDefault ["busyTicks",0])>=60 && {!(_road getOrDefault ["booking",false])}) then {
            _p set ["motor","interrupted"];
            diag_log format ["[AFW] District reservation delayed | %1 | existing ticket %2",_dest,_team # 2];
            _p set ["dispatchNote","Sela Manu: Our existing duty still needs us. The reserve load is available to the PMC at HQ."];
        } else {if !(_road getOrDefault ["booking",false]) then {_p set ["busyTicks",(_p getOrDefault ["busyTicks",0])+1]}};
    };
};
if (_held && {_p get "motor"=="queued"} && {_team # 0=="" && {_team # 2==""}} && {_run getOrDefault ["assignment",""]=="" || {_run getOrDefault ["dutyFinished",false]}} && {AFW_state get "districtTurn" isEqualTo []}) then {
    [_run,_players,_team,_dest] call AFW_fnc_liaisonDuty;
};
if (_p get "motor"=="travelling" && {_team # 2=="district-freight"}) then {
    [_run,_players,_team,_dest] call AFW_fnc_liaisonDuty;
};
if (_road getOrDefault ["booking",false] && {_p get "motor"=="arrived"} && {_team # 0=="" && {_team # 2==""}} && {_run getOrDefault ["assignment",""]=="" || {_run getOrDefault ["dutyFinished",false]}} && {AFW_state get "districtTurn" isEqualTo []}) then {
    [_run,_players,_team,_dest] call AFW_fnc_liaisonDuty;
};
if (_p get "leg"=="defence") then {
    private _result=(AFW_state get "nasuaReceipt") param [1,""];
    if (_result!="") then {
        if (_result=="held") then {
            _p set ["yard","received"]; _p set ["field",""]; _p set ["leg","done"];
            _p set ["fieldNote","Ana Tane, Nasua: The repaired service offroad is released. Workshop bookings can resume."];
        } else {
            _p set ["leg","collect"];
            _p set ["packagePos",+((AFW_state get "anchors") get "stationRoad")];
            _p set ["fieldNote","Nasua dispatcher: Yard lost. Take the reserve spares from the station road to the mechanics' refuge to reopen offroad bookings."];
        };
    };
};
if (_p get "leg"=="carry") then {
    private _holder=_p get "holder";
    private _index=_players findIf {alive _x && {getPlayerUID _x==_holder || {netId _x==_holder}}};
    if (_index<0) then {
        _p set ["leg","collect"]; _p deleteAt "holder";
        _p set ["fieldNote","Field desk: The courier lost contact. Collect the same load at its last confirmed position."];
    } else {_p set ["packagePos",getPosATL (_players # _index)]};
};
if ("supplier-relay" in (AFW_state get "ledger") && {!("/signal" in _p)} && {_p get "motor" in ["queued","travelling","interrupted"]}) then {
    private _age=(_p getOrDefault ["signalAge",0])+1; _p set ["signalAge",_age];
    if (_age>=8) then {_p set ["/signal",format ["%1 · Motor-pool receiver: A load was called for %2. Arrival unconfirmed.",[daytime,"HH:MM"] call BIS_fnc_timeToString,["Nasua","Ouméré"] select (_dest=="clinic")]]};
};
// Materialise one visible reserve load only where a visitor can see it; its saved identity is the duty and field leg.
private _field=_p get "field";
private _prop=AFW_serviceObjects getOrDefault ["priorityPackage",objNull];
private _leg=_p get "leg";
private _visible=false;
if (_field!="" && {_leg in ["collect","carry"]}) then {
    private _pos=_p getOrDefault ["packagePos",AFW_prioritySites get (["parts","fuel"] select (_field=="clinic"))];
    _visible=_players findIf {_x distance2D _pos < 180}>=0;
    if (_visible) then {
        if (!isNull _prop && {(_prop getVariable ["AFW_freightRole",[]]) isNotEqualTo ["collect",_field]}) then {deleteVehicle _prop; _prop=objNull};
        if (isNull _prop) then {
            _prop=createVehicle [(["Land_PlasticCase_01_small_F","Land_CanisterFuel_F"] select (_field=="clinic")),_pos,[],0,"CAN_COLLIDE"];
            _prop setVariable ["AFW_freightRole",["collect",_field],true];
            _prop enableSimulationGlobal false; _prop allowDamage false;
            AFW_serviceObjects set ["priorityPackage",_prop];
        };
        if (_leg=="carry") then {
            private _holder=_players select {getPlayerUID _x==_p get "holder" || {netId _x==_p get "holder"}};
            if (_holder isNotEqualTo [] && {attachedTo _prop != (_holder # 0)}) then {_prop attachTo [_holder # 0,[0,-0.22,0.02],"pelvis",true]};
        } else {if (!isNull attachedTo _prop) then {detach _prop}; _prop setPosATL _pos};
    };
};
if (!_visible && {!isNull _prop}) then {deleteVehicle _prop; AFW_serviceObjects deleteAt "priorityPackage"};

// Keep a receiving clerk at the desk while a visitor is there.
private _handover=objNull;
{
    private _site=_x;
    private _key="freightReceiver-"+_site;
    private _receiver=AFW_serviceObjects getOrDefault [_key,objNull];
    private _bay=AFW_prioritySites get _site;
    private _near=_players findIf {_x distance2D _bay<180}>=0;
    if (!_near && {!isNull _receiver}) then {deleteVehicle _receiver; AFW_serviceObjects deleteAt _key};
    if (_near && {_field==_site} && {_leg=="carry"}) then {
        if (isNull _receiver) then {
            _receiver=createAgent ["C_Man_casual_3_F_tanoan",_bay,[],0,"NONE"];
            _receiver setPosATL _bay;
            _receiver setCaptive true; _receiver allowDamage false; _receiver disableAI "MOVE";
            _receiver setVariable ["AFW_freightRole",["deliver",_field],true];
            AFW_serviceObjects set [_key,_receiver];
        };
        _handover=_receiver;
    };
} forEach ["yard","clinic"];
private _targets=[_prop,_handover];
if (_targets isNotEqualTo (missionNamespace getVariable ["AFW_freightTargets",[]])) then {
    missionNamespace setVariable ["AFW_freightTargets",_targets,true];
};

// A player returning to the roadside clinic can see whether its single reserve is on hand.
private _bay=AFW_prioritySites get "clinic";
private _stock=AFW_serviceObjects getOrDefault ["clinicReserve",objNull];
private _show=_p get "clinic"=="received" && {_players findIf {_x distance2D _bay<180}>=0};
if (_show && {isNull _stock}) then {
    _stock=createVehicle ["Land_MetalBarrel_F",_bay getPos [2,90],[],0,"CAN_COLLIDE"];
    _stock allowDamage false; _stock enableSimulationGlobal false;
    AFW_serviceObjects set ["clinicReserve",_stock];
};
if (!_show && {!isNull _stock}) then {deleteVehicle _stock;AFW_serviceObjects deleteAt "clinicReserve"};
