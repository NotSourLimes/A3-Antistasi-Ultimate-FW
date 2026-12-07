// The post owns the vehicle and these two roster slots across both duties.
params ["_players"];
if (!isServer || {isRemoteExecuted} || {_players isEqualTo []}) exitWith {};
private _run = AFW_state get "serviceRun";
private _campaign = AFW_state get "campaign";
private _north = (_campaign get "districts") get "north";
private _post = _north get "post";
private _anchors = AFW_state get "anchors";
private _road = _anchors get "enquiryRoad";
private _id = "LR-SERVICE-01";
if (count _run == 0) then {
    if (_north get "status" != "operating") exitWith {};
    private _free = (keys _post) select {private _entry=_post get _x; _entry # 0 == "fit" && {_entry # 2 == "post"}};
    _free sort true;
    if (count _free < 2) exitWith {};
    private _crew = createHashMap;
    {
        (_post get _x) set [2,_id];
        _crew set [_x,[true,0,+_road,true]];
    } forEach (_free select [0,2]);
    _run = createHashMapFromArray [["phase","scheduled"],["clock",0],["position",+_road],["vehicleDamage",0],
        ["direction",0],["fuel",1],["crew",_crew],["reported",false],["note","Momea workshop dispatcher: An occupation service truck is due at the village road. We do not know whether it will reach the post."],
        ["priority",""],["assignment",""],["assignmentTicks",0],["witness",""],["receiverReport",""]];
    // Carry the very same van and its route forward when the occupation work order opens later.
    private _priorities=AFW_state getOrDefault ["priorities",createHashMap];
    private _pool=_priorities getOrDefault ["motorPool",createHashMap];
    {if (_x!="assignment") then {_run set [_x,_y]}} forEach _pool;
    _priorities deleteAt "motorPool";
    AFW_state set ["serviceRun",_run];
};
if (count _run == 0) exitWith {};
[_run,_players] call AFW_fnc_servicePolice;
private _phase = _run get "phase";
private _ticks = (_run get "clock")+1;
if !(_phase in ["completed","disabled","abandoned"]) then { _run set ["clock",_ticks] };
private _team = (_campaign get "teams") get "Lantern Liaison";
private _assignment = _run get "assignment";
private _nearVillage=_players findIf {_x distance2D _road < 500} >= 0;
private _decisionAt=[360,100] select (_run get "priority" != "" || {_nearVillage});
if (_assignment == "" && {_ticks >= _decisionAt} && {_team # 2 == ""} && {_team # 0 == ""} && {(AFW_state get "districtTurn") isEqualTo []}) then {
    private _pickup = (_run get "priority") != "yard" && {AFW_state get "duty" != "station" || {_run get "priority" == "clinic"}};
    private _fund = AFW_state get "resistanceFund";
    private _needsRide = ((AFW_state get "streetCase") # 0) != "opened";
    private _drive = _pickup && {_needsRide} && {_fund >= 20} && {!("clinic-transport" in (AFW_state get "resistanceLedger"))};
    if (_drive) then {
        AFW_state set ["resistanceFund",_fund-20]; (AFW_state get "resistanceLedger") set ["clinic-transport",[-20,"Clinic transport for Lantern Liaison"]];
    };
    _assignment = ["workshop cover","clinic transport"] select _drive;
    _run set ["assignment",_assignment];
    _team set [2,_id];
    _run set ["assignmentNote",format ["Sela Manu: Lantern Liaison took %1. Station car status at departure was %2.",_assignment,AFW_state get "duty"]];
};
private _parkedFreight=(AFW_state getOrDefault ["roadDuty",createHashMap]) getOrDefault ["booking",false] && {_run getOrDefault ["dutyFinished",false]} &&
    {((AFW_state get "priorities") get "motor") in ["queued","arrived"]};
if (!_parkedFreight) then {[_run,_players,_team] call AFW_fnc_liaisonDuty};
private _receiver = "supplier-relay" in (AFW_state get "ledger");
if (!((AFW_state get "duty") in ["outbound","attending"]) || {(_run getOrDefault ["signal",[]]) param [1,""] != AFW_state get "dutyCase"}) then {_run deleteAt "signal"};
if ((AFW_state get "dutyCase") find "LOAN-"!=0 && {_receiver} && {_run get "receiverReport" == ""} && {AFW_state get "duty" in ["outbound","attending"]}) then {
    private _signal = _run getOrDefault ["signal",[],true];
    if (_signal isEqualTo []) then {_run set ["signal",[+date,AFW_state get "dutyCase",0]]} else {
        _signal set [2,(_signal # 2)+1];
        if (_signal # 2 >= 8 && {_signal # 1 == AFW_state get "dutyCase"}) then {
            _run set ["receiverReport",format ["La Rochelle station radio, %1:%2. A car was tasked near Momea. Destination approximate. Caller and subject unknown.",_signal # 0 # 3,_signal # 0 # 4]];
        };
    };
};
if (_phase in ["completed","disabled","abandoned"]) exitWith {
    private _vehicle=AFW_serviceObjects getOrDefault ["vehicle",objNull];
    private _where=_run get "position";
    if (isNull _vehicle) then {
        if (_phase != "completed" && {_players findIf {_x distance2D _where < 500} >= 0}) then {
            _vehicle=createVehicle ["B_Truck_01_transport_F",_where,[],0,"CAN_COLLIDE"];
            _vehicle setDir (_run get "direction"); _vehicle setDamage (_run get "vehicleDamage");
            if (_phase == "disabled" && {alive _vehicle}) then {_vehicle setHitPointDamage ["HitEngine",1]};
            _vehicle setFuel (_run get "fuel"); _vehicle setPlateNumber "LR SV01"; _vehicle lock 2;
            _vehicle setVariable ["AFW_actorId",_id,true]; AFW_serviceObjects set ["vehicle",_vehicle];
        };
    } else {
        if (_players findIf {_x distance2D _vehicle < 700} < 0 && {crew _vehicle findIf {isPlayer _x} < 0}) then {
            call AFW_fnc_serviceCheckpoint;
            {deleteVehicle (AFW_serviceObjects getOrDefault [_x,objNull]); AFW_serviceObjects deleteAt _x} forEach keys (_run get "crew");
            deleteVehicle _vehicle; AFW_serviceObjects deleteAt "vehicle";
            private _group=AFW_serviceObjects getOrDefault ["group",grpNull]; if (!isNull _group) then {deleteGroup _group}; AFW_serviceObjects deleteAt "group";
        };
    };
};
private _recall = _north get "status" != "operating";
if (_phase == "scheduled" && {!_recall} && {_ticks < ([720,150] select _nearVillage)}) exitWith {};
private _truck = AFW_serviceObjects getOrDefault ["vehicle",objNull];
private _pos = _run get "position";
if (!isNull _truck) then { _pos=getPosATL _truck };
private _near = _players findIf {_x distance2D _pos < ([500,700] select (!isNull _truck))} >= 0;
private _goal = [_anchors get "stationRoad",_road] select (_phase == "patrol");
if (_phase == "scheduled") then {
    _phase="delivery"; _run set ["phase",_phase]; _run set ["clock",0];
    _run set ["note","Momea dispatcher: The occupation service truck is heading for La Rochelle. Watch the village road or send the desk a sighting."];
};
private _crew = _run get "crew";
if (_near && {isNull _truck}) then {
    private _roads=_pos nearRoads 95;
    if (_roads isNotEqualTo []) then {
        private _roadObject=_roads # 0;
        {if (_x distance2D _pos < _roadObject distance2D _pos) then {_roadObject=_x}} forEach _roads;
        _pos=getPosATL _roadObject; _pos set [2,0];
    };
    _truck = createVehicle ["B_Truck_01_transport_F",_pos,[],0,"NONE"];
    _truck setDir (_run get "direction"); _truck setDamage (_run get "vehicleDamage"); _truck setFuel (_run get "fuel");
    private _hitPoints=_run getOrDefault ["hitPoints",[[],[]]];
    {_truck setHitPointDamage [_x,(_hitPoints # 1) # _forEachIndex]} forEach (_hitPoints # 0);
    _truck setVariable ["AFW_actorId",_id,true]; _truck setPlateNumber "LR SV01"; _truck lock 2;
    AFW_serviceObjects set ["vehicle",_truck];
    private _group = createGroup [Occupants,true];
    AFW_serviceObjects set ["group",_group];
    private _ids=keys _crew; _ids sort true;
    {
        private _entry=_crew get _x;
        if !(_entry # 0) then {continue};
        private _unit=_group createUnit ["B_Soldier_F",if (_entry # 3) then {_pos} else {_entry # 2},[],0,"NONE"];
        _unit setDamage (_entry # 1); _unit setVariable ["AFW_campaignActor",_x,true];
        AFW_serviceObjects set [_x,_unit];
        if (_entry # 3) then {
            if (isNull driver _truck) then {_unit assignAsDriver _truck; _unit moveInDriver _truck} else {_unit assignAsCargo _truck; _unit moveInCargo _truck};
        };
    } forEach _ids;
    _group move _goal;
};
private _result="";
if (!isNull _truck) then {
    [_run,_truck,_goal] call AFW_fnc_roadRecovery;
    call AFW_fnc_serviceCheckpoint;
    _pos=_run get "position";
    if (!alive _truck || {!canMove _truck}) then {_result="disabled"};
    if (_result == "" && {(values _crew) findIf {_x # 0} < 0}) then {_result="abandoned"};
    if (_result == "" && {isNull driver _truck}) then {
        private _fit=(keys _crew) select {alive (AFW_serviceObjects getOrDefault [_x,objNull])};
        if (_fit isNotEqualTo []) then { (AFW_serviceObjects get (_fit # 0)) assignAsDriver _truck; [AFW_serviceObjects get (_fit # 0)] orderGetIn true };
    };
    if (!_near && {_result == ""} && {!(_run getOrDefault ["roadBlocked",false])}) then {
        {deleteVehicle (AFW_serviceObjects getOrDefault [_x,objNull]); AFW_serviceObjects deleteAt _x} forEach (keys _crew);
        deleteVehicle _truck; AFW_serviceObjects deleteAt "vehicle"; deleteGroup (AFW_serviceObjects get "group"); AFW_serviceObjects deleteAt "group";
    };
} else {
    if (_run getOrDefault ["roadBlocked",false]) exitWith {};
    private _distance = _pos distance2D _goal;
    _pos=_pos getPos [8 min _distance,_pos getDir _goal];
    _run set ["position",_pos];
};
if (_result == "" && {_pos distance2D _goal < 35}) then {
    if (_phase == "delivery" && {!_recall}) then {
        _run set ["phase","patrol"]; _run set ["note","La Rochelle depot clerk: The truck arrived. The post has sent the same crew and vehicle back on road duty."];
        if (!isNull _truck) then {(AFW_serviceObjects get "group") move _road};
    } else {_result="completed"};
};
if (_result != "") then {
    _run set ["phase",_result];
    {
        private _entry=_post get _x;
        if (isNull _truck && {_y # 3}) then {_y set [2,+_pos]};
        if (_entry # 2 == _id) then {_entry set [0,["lost","fit"] select (_y # 0)]; _entry set [2,["","post"] select (_y # 0)]};
    } forEach _crew;
    _run set ["note",if (_result == "completed") then {"La Rochelle depot clerk: The occupation completed its road duty and brought the truck back."} else {"Momea workshop dispatcher: The service truck is out of occupation use. The post cancelled its remaining motor duty."}];
    ["north",_id,_phase,_result,_run get "note"] call AFW_fnc_campaignLog;
};
