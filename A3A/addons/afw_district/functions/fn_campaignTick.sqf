params ["_players"];
private _campaign = AFW_state get "campaign";
call AFW_fnc_campaignLegacy;
[_players] call AFW_fnc_withdrawalTick;
[_players] call AFW_fnc_campaignWorld;
[_players] call AFW_fnc_depotWorld;
[_players] call AFW_fnc_shelterRelief;
["check",_players isNotEqualTo []] call AFW_fnc_assembly;
private _op = _campaign get "active";
if (count _op == 0 || {_players isEqualTo [] && {(allPlayers - entities "HeadlessClient_F") isEqualTo []}}) exitWith {};
private _stage = _op get "stage";
if !(_stage in ["escort","field","evacuating"]) exitWith {};

private _kind = _op get "kind";
private _id = _op get "id";
private _district = _op get "district";
private _profile = AFW_campaignWorld select (AFW_campaignWorld findIf {_x # 0 == _district});
private _sites = _profile # 5;
private _scene = if (_kind == "recovery") then {_op get "vehicleSite"} else {_op get "position"};
private _near = _players findIf {_x distance2D _scene < 200 || {
    _stage == "evacuating" && {_x distance2D (_sites get "refuge") < 200}
}} >= 0;
if (_near) then { [_op,true] call AFW_fnc_campaignActors };
if (AFW_campaignOrders getOrDefault ["active",""] != _id && {!_near}) exitWith {};
AFW_campaignOrders set ["active",_id];
private _ticks = (_op get "ticks") + 1;
_op set ["ticks",_ticks];
_op set ["absence",if (_near) then {0} else {(_op get "absence") + 1}];
if (_kind == "depot") exitWith { [_op,_players] call AFW_fnc_depotTick };
private _enemy = [_op,"enemy"] call AFW_fnc_campaignLiving;
private _civil = [_op,"civil"] call AFW_fnc_campaignLiving;
private _military = AFW_campaignAi getOrDefault ["enemy",grpNull];
private _armed = _op get "mode" == "armed";
private _hallLost = _op getOrDefault ["hallLost",false];
private _fallBack = _armed && {count _enemy <= 1 || {_ticks >= 95 && {!_hallLost}}};
if (!isNull _military && {local _military}) then {
    private _order = ["contest","withdraw"] select _fallBack;
    if (AFW_campaignOrders getOrDefault ["enemy",""] != _order) then {
        AFW_campaignOrders set ["enemy",_order];
        private _position = if (_fallBack) then {_sites get "opposition"} else {_scene};
        private _waypoint = _military addWaypoint [_position,0];
        _waypoint setWaypointType (["SAD","MOVE"] select _fallBack);
        _waypoint setWaypointCompletionRadius 12;
        if (_fallBack) then {
            _military setCombatMode "GREEN";
            _waypoint setWaypointSpeed "FULL";
        };
        _military setCurrentWaypoint _waypoint;
        [_district,_id,"military",_order,count _enemy] call AFW_fnc_campaignLog;
    };
};
private _safe = if (_armed) then {
    _fallBack && {(_enemy findIf {_x distance2D _scene < 30}) < 0}
} else { _ticks >= 8 };
if (_op getOrDefault ["safe",false] != _safe) then {
    _op set ["safe",_safe];
    [_district,_id,"field",["contested","safe"] select _safe,"local situation changed"] call AFW_fnc_campaignLog;
};
if (_kind == "council") then {
    if (_stage == "field" && {_safe} && {_ticks >= 13} && {count (_civil select {_x distance2D _scene < 32}) >= 2}) exitWith {
        ["signed","Nasua council clerk: Both delegates signed. The hall is in civic hands."] call AFW_fnc_campaignFinish;
    };
    if (_stage == "field" && {_armed} && {!_fallBack}) then {
        private _heldByOpposition = (_enemy findIf {_x distance2D _scene < 24}) >= 0 &&
            {_players findIf {_x distance2D _scene < 25} == -1};
        private _pressure = if (_heldByOpposition) then {(_op getOrDefault ["hallPressure",0]) + 1} else {0};
        _op set ["hallPressure",_pressure];
        if (_pressure >= 22) then {
            _stage = "evacuating";
            _ticks = 0;
            _op set ["stage",_stage];
            _op set ["ticks",0];
            _op set ["hallLost",true];
            [_district,_id,"field","evacuating","opposition retained the hall against an uncovered delegation"] call AFW_fnc_campaignLog;
        };
    };
    if (_stage == "evacuating" && {!(AFW_campaignOrders getOrDefault ["escort",false])}) then {
        AFW_campaignOrders set ["escort",true];
        {
            if (local _x) then { _x doMove (_sites get "refuge") };
        } forEach _civil;
    };
    if (_civil isEqualTo [] || {_op get "absence" >= 50} || {_ticks >= 230}) then {
        ["hall lost",localize (["STR_AFW_R06_COUNCIL_LOST","STR_AFW_R06_DEPOT_LOST"] select (_kind == "depot"))] call AFW_fnc_campaignFinish;
    };
} else {
    if (_op get "team" != "" && {_ticks >= 18} && {!(_op get "teamReady")}) then {
        _op set ["teamReady",true];
        [_district,_op get "team","arranging support","safe key at co-op","the team prepared the replacement key and clinic rendezvous"] call AFW_fnc_campaignLog;
    };
    if (_civil isEqualTo [] || {_op get "absence" >= 70} || {_ticks >= 240}) then {
        ["crew missing",localize "STR_AFW_R06_LAMI_LOST"] call AFW_fnc_campaignFinish;
    };
};
