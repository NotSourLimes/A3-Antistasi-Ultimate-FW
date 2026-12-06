// The player must accompany the workers. They operate the site, and the liaison records the result.
params ["_op","_players"];
private _id = _op get "id";
private _district = _op get "district";
private _stage = _op get "stage";
private _sites = (AFW_campaignWorld # 2) # 5;
private _depot = _sites get "meeting";
private _shelter = _sites get "refuge";
private _goal = [_depot,_shelter] select (_stage == "evacuating");
private _crew = [_op,"civil"] call AFW_fnc_campaignLiving;
private _enemy = [_op,"enemy"] call AFW_fnc_campaignLiving;
private _armed = _op get "mode" == "armed";
private _enemyNear = _enemy findIf {_x distance2D _depot < 39} >= 0;
private _partyNear = _players findIf {_x distance2D _depot < 32} >= 0;
private _ticks = _op get "ticks";
// Bounded, server-side observations on the reported stretch. Traffic does not own the pump.
if (_ticks in [1,15,30] && {_players findIf {_x distance2D _depot < 200} >= 0}) then {
    private _nearCars = nearestObjects [_depot,["Car"],120];
    private _sample = (_nearCars select [0,5]) apply {
        [typeOf _x,_x getVariable ["AFW_actorId","unregistered"],round speed _x,round getDir _x,local driver _x,getPosATL _x]
    };
    [_district,_id,"depot approach",_stage,_sample] call AFW_fnc_campaignLog;
};
private _detachment = AFW_campaignAi getOrDefault ["enemy",grpNull];
private _retreat = _armed && {count _enemy <= 1 || {_stage == "field" && {_ticks >= 84} && {_partyNear}}};
private _order = ["push","break contact"] select _retreat;
if (!isNull _detachment && {local _detachment} && {AFW_campaignOrders getOrDefault ["enemy",""] != _order}) then {
    AFW_campaignOrders set ["enemy",_order];
    private _marker = [_depot,_sites get "opposition"] select _retreat;
    private _wp = _detachment addWaypoint [_marker,0];
    _wp setWaypointType (["SAD","MOVE"] select _retreat);
    if (_retreat) then { _detachment setCombatMode "GREEN"; _wp setWaypointSpeed "FULL" };
    _detachment setCurrentWaypoint _wp;
    [_district,_id,"occupation detail",_order,format ["remaining %1, destination %2",count _enemy,_marker]] call AFW_fnc_campaignLog;
};
if (_crew isEqualTo []) exitWith {
    ["hall lost","Lantern Liaison: No worker reached safety. The clinic depot is closed."] call AFW_fnc_campaignFinish;
};
if (_stage == "escort" && {!(_op getOrDefault ["departed",false])} && {_crew findIf {_x distance2D _shelter > 24} >= 0}) then {
    _op set ["departed",true];
    [_district,_id,"roadside shelter","under escort","crew left the shelter"] call AFW_fnc_campaignLog;
};
if (_stage in ["escort","evacuating"]) then {
    private _stalled = false;
    {
        if (!local _x) then {continue};
        private _site = getPosATL _x;
        if (_site distance2D _goal < 12) then {continue};
        private _worker = _x;
        private _accompanied = _players findIf {_x distance2D _worker < 48} >= 0;
        private _key = _x getVariable ["AFW_campaignActor",""];
        private _watch = AFW_campaignOrders getOrDefault [_key,[[],0,false,[]]];
        private _newDestination = (_watch param [3,[]]) isNotEqualTo _goal;
        private _blocked = if (!_newDestination && {_accompanied} && {(_watch # 0) isNotEqualTo []} && {_site distance2D (_watch # 0) < 2.5}) then {(_watch # 1) + 1} else {0};
        if (_newDestination || {(_watch # 2) != _accompanied}) then {
            _x stop (!_accompanied);
            if (_accompanied) then { _x doMove _goal };
        };
        if (_blocked == 12) then { _x doMove _goal };
        if (_blocked >= 18 && {_accompanied}) then { _stalled = true };
        AFW_campaignOrders set [_key,[if (_blocked == 0) then {_site} else {_watch # 0},_blocked,_accompanied,+_goal]];
    } forEach _crew;
    if (_stalled && {!(_op getOrDefault ["stalled",false])}) then {
        [_district,_id,"escort","waiting","crew needs guidance at the roadside"] call AFW_fnc_campaignLog;
    };
    _op set ["stalled",_stalled];
};
private _arrived = {_x distance2D _goal < 14} count _crew;
if (_stage == "evacuating" && {_arrived == count _crew} && {_players findIf {_x distance2D _shelter < 27} >= 0}) exitWith {
    ["evacuated","Lantern Liaison: The surviving workers reached Ouméré roadside shelter. The occupation kept the depot."] call AFW_fnc_campaignFinish;
};
if (_stage == "escort" && {_arrived == count _crew} && {_partyNear}) then {
    _op set ["stage","field"];
    _op set ["ticks",0];
    _stage = "field";
    [_district,_id,"escort","field","workers at the depot; hold while they bring the fuel pump online"] call AFW_fnc_campaignLog;
};
if (_stage == "field") then {
    private _mina = AFW_campaignObjects getOrDefault [_id + "-delegate-2",objNull];
    private _reason = switch true do {
        case (!alive _mina): {"Mina is missing. Bring the surviving crew to shelter."};
        case (lifeState _mina == "INCAPACITATED" || {_mina getVariable ["incapacitated",false]} || {_mina getVariable ["ACE_isUnconscious",false]}): {"Mina needs medical help at the pump."};
        case (_mina distance2D _depot >= 14): {"Waiting for Mina. Walk with her to the pump."};
        case (!_partyNear): {"Escort away. Return to the workers at the pump."};
        case (_enemyNear): {"Work paused. A hostile is close to the depot."};
        default {"Mina is repairing the fuel pump."};
    };
    private _canWork = _reason == "Mina is repairing the fuel pump.";
    if (_reason != _op getOrDefault ["workReason",""]) then {
        _op set ["workReason",_reason]; _op set ["workAt",+date];
        [_district,_id,"pump",_reason,[_op getOrDefault ["depotWork",0],_arrived,_partyNear]] call AFW_fnc_campaignLog;
    };
    private _work = _op getOrDefault ["depotWork",0];
    if (_canWork) then { _work = _work + 1; _op set ["depotWork",_work] };
    _op set ["safe",_canWork];
    if (_work >= ([14,32] select _armed)) exitWith {
        private _lead = _crew findIf {_x getVariable ["AFW_campaignActor",""] == (_id + "-delegate-1")};
        private _source = if (_lead >= 0) then {"Alain Varo, depot foreman"} else {name (_crew # 0) + ", depot worker"};
        ["operating",_source + ": The crew got the pump running. The clinic has its fuel. Lantern Liaison recorded the handover."] call AFW_fnc_campaignFinish;
    };
    private _pressure = if (_enemyNear && {!_partyNear}) then {(_op getOrDefault ["hallPressure",0]) + 1} else {0};
    _op set ["hallPressure",_pressure];
    if (_pressure >= 19) then {
        _op set ["stage","evacuating"];
        _op set ["ticks",0];
        _op set ["hallLost",true];
        [_district,_id,"field","evacuating","depot overrun; escort the workers to the roadside shelter"] call AFW_fnc_campaignLog;
    };
};
if ((((AFW_state get "campaign") get "active") getOrDefault ["id",""]) == _id && {
    (_op get "absence") >= 68 || {(_op get "ticks") >= 300}
}) then {
    ["hall lost","Lantern Liaison: The escort did not reach an open depot or a staffed shelter. The clinic has asked for another supply route."] call AFW_fnc_campaignFinish;
};
