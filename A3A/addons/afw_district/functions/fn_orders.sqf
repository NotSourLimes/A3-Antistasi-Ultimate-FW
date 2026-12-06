if (!isServer || {isRemoteExecuted}) exitWith {};

private _anchors = AFW_state get "anchors";
private _duty = AFW_state get "duty";
private _nasua = AFW_state get "nasua";
private _result = (AFW_state get "nasuaReceipt") param [1, ""];
private _yard = _anchors get "yard";
private _staging = _anchors get "staging";
private _refuge = _anchors get "refuge";

private _issue = {
    params ["_role", "_key", "_destination", "_type", "_radius"];
    private _group = AFW_groups getOrDefault [_role, grpNull];
    if (isNull _group || {!local _group} || {units _group findIf {alive _x} == -1}) exitWith {};
    if (AFW_issuedOrders getOrDefault [_role, ""] == _key) exitWith {};
    for "_i" from (count waypoints _group - 1) to 0 step -1 do { deleteWaypoint [_group, _i] };
    private _waypoint = _group addWaypoint [_destination, 0];
    _waypoint setWaypointType _type;
    _waypoint setWaypointCompletionRadius _radius;
    if (_role == "police") then { _waypoint setWaypointSpeed "LIMITED" };
    if (_role == "repair") then {
        _waypoint setWaypointSpeed "FULL";
        _waypoint setWaypointBehaviour "AWARE";
        { _x allowFleeing 0 } forEach units _group;
    };
    _group setCurrentWaypoint _waypoint;
    AFW_issuedOrders set [_role, _key];
};

private _car = AFW_objects getOrDefault [AFW_profile get "carId", objNull];
private _driver = AFW_objects getOrDefault [AFW_profile get "driverId", objNull];
private _investigator = AFW_objects getOrDefault [AFW_profile get "investigatorId", objNull];
private _police = AFW_groups getOrDefault ["police", grpNull];
if (((AFW_state get "serviceRun") getOrDefault ["incident",""]) != "responding" && {!("momea" in AFW_resumePending)} && {alive _car} && {local _car} &&
    {!isNull _police} && {local _police} && {!isNull _driver} &&
    {local _driver} && {local _investigator || {isNull _investigator}}) then {
    if (alive _driver && {leader _police != _driver}) then { _police selectLeader _driver };

    if (_duty in ["station", "attending", "unavailable"]) then {
        ["police", _duty, getPosATL _car, "HOLD", 10] call _issue;
        if (_duty == "attending" && {AFW_issuedOrders getOrDefault ["dutyCrew", ""] != "attending"}) then {
            AFW_issuedOrders set ["dutyCrew", "attending"];
            _driver disableAI "PATH";
            if (alive _investigator) then {
                // A separate group keeps the driver from recalling the investigator during the interview.
                private _interview = createGroup [civilian, true];
                [_investigator] joinSilent _interview;
                _interview setBehaviourStrong "CARELESS";
                _interview setCombatMode "BLUE";
                [_investigator] orderGetIn false;
                [_investigator] allowGetIn false;
                unassignVehicle _investigator;
                if (objectParent _investigator == _car) then { moveOut _investigator };
                private _scene = if (AFW_state get "dutyCase" == (AFW_profile get "serviceCaseId")) then {
                    ((AFW_state get "streetSites") # 2) # 2
                } else { _anchors get "momea" };
                if ((AFW_state get "dutyCase") find "LOAN-"==0) then {_scene=AFW_state get "civilScene"};
                _investigator doMove _scene;
                ["interview-order", format ["driver %1 | investigator %2 | seated %3",
                    _driver getVariable "AFW_actorId", _investigator getVariable "AFW_actorId", objectParent _investigator == _car]] call AFW_fnc_logDuty;
            };
        };
    } else {
        private _outbound = _duty in ["outbound", "delayed-outbound"];
        private _routeKey = ["returning", "outbound"] select _outbound;
        if (AFW_issuedOrders getOrDefault ["dutyCrew", ""] != _routeKey) then {
            AFW_issuedOrders set ["dutyCrew", _routeKey];
            if (alive _driver && {driver _car != _driver}) then {
                _car lock 0;
                _driver assignAsDriver _car;
                [_driver] orderGetIn true;
            };
            if (alive _investigator) then {
                if (group _investigator != _police) then { [_investigator] joinSilent _police };
                [_investigator] allowGetIn true;
                if (objectParent _investigator != _car) then {
                    _car lock 0;
                    _investigator assignAsCargo _car;
                    [_investigator] orderGetIn true;
                    ["board-order", _routeKey] call AFW_fnc_logDuty;
                };
            };
        };
        if (driver _car == _driver && {alive _driver} &&
            {!alive _investigator || {objectParent _investigator == _car}}) then {
            _driver enableAI "PATH";
            if (locked _car < 2) then { _car lock 2 };
            private _endpoint = _anchors get (["station", "enquiryRoad"] select _outbound);
        if (_outbound && {(AFW_state get "dutyCase") find "LOAN-"==0}) then {_endpoint=AFW_state get "civilEndpoint"};
            ["police", _routeKey, _endpoint, "MOVE", 12] call _issue;
        };
    };
};

if (_nasua == "offered") exitWith {};
switch (_nasua) do {
    case "muster": {
        ["occupation", "staged", _staging, "HOLD", 20] call _issue;
        ["allies", "defend", _yard, "HOLD", 20] call _issue;
    };
    case "contact";
    case "evacuating": {
        if (AFW_state get "occupationOrder" == "break-off") then {
            ["occupation", "break-off", _staging, "MOVE", 30] call _issue;
        } else {
            ["occupation", "contest", _yard, "SAD", 30] call _issue;
        };
        ["allies", "defend", _yard, "HOLD", 20] call _issue;
    };
    case "resolved": {
        private _turn = AFW_state getOrDefault ["districtTurn", []];
        if (_turn isNotEqualTo [] && {_turn # 4 != "unavailable"}) then {
            ["allies", _turn # 4, _turn # 1, "MOVE", 15] call _issue;
        };
        if (_result == "held") then {
            ["occupation", "break-off", _staging, "MOVE", 30] call _issue;
            if (_turn isEqualTo []) then { ["allies", "defend", _yard, "HOLD", 20] call _issue };
        } else {
            ["occupation", "occupy", _yard, "HOLD", 25] call _issue;
            if (_turn isEqualTo []) then { ["allies", "withdraw", _refuge, "MOVE", 25] call _issue };
        };
    };
};
if (_nasua == "evacuating") then {
    ["repair", "evacuate", _refuge, "MOVE", 10] call _issue;
};
if (_nasua == "resolved" && {_result != "held"} && {AFW_issuedOrders getOrDefault ["repair", ""] != "settled"}) then {
    private _crew = AFW_groups getOrDefault ["repair", grpNull];
    if (!isNull _crew && {local _crew}) then {
        for "_i" from (count waypoints _crew - 1) to 0 step -1 do { deleteWaypoint [_crew, _i] };
        { doStop _x } forEach units _crew;
        AFW_issuedOrders set ["repair", "settled"];
    };
};
