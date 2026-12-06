if (!isServer || {isRemoteExecuted}) exitWith {};

private _anchors = AFW_state get "anchors";
private _players = allPlayers select {side group _x == teamPlayer && {getPlayerUID _x != "" || {hasInterface && {_x == player}}} &&
    {alive _x} && {lifeState _x != "INCAPACITATED"}
    && {!(_x getVariable ["ACE_isUnconscious", false])} && {!(_x getVariable ["incapacitated", false])}};

// Keep restored encounters at their checkpoint until a player returns to the area.
{
    private _job = _x;
    private _positions = if (_job == "nasua") then {
        [_anchors get "yard", _anchors get "refuge"]
    } else {
        private _car = AFW_objects getOrDefault [AFW_profile get "carId", objNull];
        [_anchors get "station", _anchors get "enquiryRoad", getPosATL _car]
    };
    if (_players findIf {
        private _playerUnit = _x;
        _positions findIf {_playerUnit distance2D _x < 210} >= 0
    } == -1) then { continue };
    {
        private _actorJob = [_x, AFW_specs get _x] call AFW_fnc_fieldContractActor;
        private _actor = AFW_objects get _x;
        if (alive _actor && {_actorJob == _job}) then { _actor enableSimulationGlobal true };
    } forEach (keys AFW_objects);
    AFW_resumePending = AFW_resumePending - [_job];
    diag_log format ["[AFW] Players returned to the restored %1 encounter.", _job];
} forEach (+AFW_resumePending);

private _active = AFW_state get "active";
private _duty = AFW_state get "duty";
private _car = AFW_objects getOrDefault [AFW_profile get "carId", objNull];
private _policeAble = count (["police"] call AFW_fnc_groupUnits) == 2;
private _momeaReady = !("momea" in AFW_resumePending);
if (_momeaReady && {_duty != "unavailable"} && {!alive _car || {!canMove _car} || {!_policeAble}}) then {
    AFW_state set ["duty", "unavailable"];
    if (_active == "momea" && {AFW_state get "momea" == "enquiry"}) then {
        ["momea", "interrupted", "The assigned duty crew or its vehicle became unavailable."] call AFW_fnc_settle;
    };
};

private _dispatch = AFW_state get "dispatch";
if (_momeaReady && {_dispatch isNotEqualTo []} && {_dispatch # 1 > 0}) then {
    private _remaining = (_dispatch # 1) - 1;
    AFW_state set ["dispatch", [_dispatch # 0, _remaining]];
    if (_remaining == 0) then {
        diag_log format ["[AFW] Field inbox received %1 for %2.", _dispatch # 0, AFW_state get "caseId"];
    };
};
if (_active == "momea" && {AFW_state get "danger" != ""}) then {
    ["momea", "danger", AFW_state get "danger"] call AFW_fnc_settle;
};
if (AFW_state get "momea" == "observe") then {
    [_players] call AFW_fnc_watchMomea;
};
_duty = AFW_state get "duty";
if (_momeaReady && {_duty in ["outbound", "delayed-outbound", "returning", "delayed-returning"]}) then {
    private _outbound = _duty in ["outbound", "delayed-outbound"];
    private _endpoint = _anchors get (["station", "enquiryRoad"] select _outbound);
        if (_outbound && {(AFW_state get "dutyCase") find "LOAN-"==0}) then {_endpoint=AFW_state get "civilEndpoint"};
    if (_car distance2D _endpoint < 20) then {
        AFW_state set ["duty", ["station", "attending"] select _outbound];
        AFW_state set ["dutyMotion", [[], 0]];
        [["returned", "arrived"] select _outbound, str getPosATL _car] call AFW_fnc_logDuty;
        if (_outbound && {AFW_state get "dutyCase" == (AFW_state get "caseId")}) then { ["arrival"] call AFW_fnc_liaison };
    } else {
        (AFW_state get "dutyMotion") params ["_origin", "_elapsed"];
        private _pos = getPosATL _car;
        private _moving = _origin isEqualTo [] || {_pos distance2D _origin > 7};
        private _motion = if (_moving) then {[_pos, 0]} else {[_origin, _elapsed + 1]};
        AFW_state set ["dutyMotion", _motion];
        private _phase = if (_outbound) then {
            ["outbound", "delayed-outbound"] select ((_motion # 1) >= 35)
        } else {
            ["returning", "delayed-returning"] select ((_motion # 1) >= 35)
        };
        if (_phase != _duty) then {
            AFW_state set ["duty", _phase];
            [_phase, str _pos] call AFW_fnc_logDuty;
        };
    };
};
if (_momeaReady && {AFW_state get "momea" == "enquiry"} && {AFW_state get "duty" == "attending"}) then {
    private _quiet = (AFW_state get "quietTime") + 1;
    AFW_state set ["quietTime", _quiet];
    if (_quiet >= 75) then {
        ["momea", "cleared", "The officers checked the reported area and found no danger."] call AFW_fnc_settle;
    };
};

[_players] call AFW_fnc_roadTick;
[_players] call AFW_fnc_priorityTick;
[_players] call AFW_fnc_overdueWorld;
[_players] call AFW_fnc_serviceTick;
[_players] call AFW_fnc_freeWorld;
[_players] call AFW_fnc_streetTick;
[_players] call AFW_fnc_nasuaTick;
call AFW_fnc_transportTick;
call AFW_fnc_districtTurn;
[_players] call AFW_fnc_campaignTick;
call AFW_fnc_orders;
call AFW_fnc_publish;
