params ["_players"];
if (!isServer || {isRemoteExecuted}) exitWith {};
private _near = _players findIf {_x distance2D ((AFW_state get "anchors") get "momea") < 170} >= 0;
private _sites = AFW_state get "streetSites";
private _street = AFW_state get "streetCase";
_street params ["_status", "_ticks"];
private _late = daytime >= 17 || {daytime < 6} || {_status != "offered"};
private _shift = ["day", "evening"] select _late;
private _roster = AFW_state get "roster";
if (_near) then {
    private _spawn = false;
    {
        _x params ["_id", "_day", "_evening"];
        if !(_id in _roster) then {
            _roster set [_id, [true, [_day, _evening] select _late, 0, 0, 1, "", []]];
            _spawn = true;
        };
    } forEach _sites;
    if (_spawn) then { call AFW_fnc_materialize };
};
{
    _x params ["_id", "_day", "_evening"];
    private _resident = AFW_objects getOrDefault [_id, objNull];
    if (!alive _resident || {!local _resident}) then { continue };
    private _key = "street-" + _id;
    if (AFW_issuedOrders getOrDefault [_key, ""] == _shift) then { continue };
    // Keep the original witness in position while the first work order needs an observation.
    if (_id == (AFW_profile get "residentId") && {AFW_state get "momea" == "observe"}) then {
        if (_resident distance2D _day > 5) then { _resident doMove _day };
        continue;
    };
    private _spot = [_day, _evening] select _late;
    if (_resident distance2D _spot > 3) then { _resident doMove _spot };
    if (_id == (AFW_profile get "residentId") && {!_late}) then { _resident setDir (_resident getDir AFW_workPoint) };
    AFW_issuedOrders set [_key, _shift];
} forEach _sites;

if (_status == "opened" && {_near} && {isNull (missionNamespace getVariable ["AFW_serviceCounter", objNull])}) then {
    private _counter = (((_sites # 2) # 2) getPos [3,45]) findEmptyPosition [0, 5, "Land_CampingTable_small_F"];
    if (_counter isNotEqualTo [] && {!surfaceIsWater _counter}) then {
        AFW_serviceCounter = createSimpleObject ["Land_CampingTable_small_F", ATLToASL _counter];
    };
};
if (!(_status in ["queued", "assigned"]) || {"momea" in AFW_resumePending}) exitWith {};
private _case = AFW_profile get "serviceCaseId";
private _duty = AFW_state get "duty";
if (_status == "queued" && {_duty == "station"} && {AFW_state get "momea" == "resolved"}) exitWith {
    _street set [0, "assigned"];
    _street set [1, 0];
    AFW_state set ["streetAttendTicks", 0];
    AFW_state set ["dutyCase", _case];
    AFW_state set ["dutyMotion", [[],0]];
    AFW_state set ["duty", "outbound"];
    ["dispatch", "La Rochelle duty desk", "The work-order crew reached the station and was assigned to the evening counter."] call AFW_fnc_streetNote;
    ["dispatched", "The one crew is now assigned to the evening counter."] call AFW_fnc_logDuty;
};
private _investigator = AFW_objects getOrDefault [AFW_profile get "investigatorId", objNull];
private _handover = (_sites # 2) # 2;
private _onSite = _status == "assigned" && {_duty == "attending"} && {AFW_state get "dutyCase" == _case}
    && {alive _investigator} && {isNull objectParent _investigator} && {_investigator distance2D _handover < 14};
private _interview = AFW_state get "streetAttendTicks";
if (_onSite) then { _interview = _interview + 1 };
AFW_state set ["streetAttendTicks", _interview];
if (_interview >= 12 && {_status == "assigned"}) exitWith {
    _street set [0, "opened"];
    AFW_state set ["duty", "returning"];
    AFW_state set ["dutyMotion", [[],0]];
    ["opened", "Toma Ratu", "The crew attended after the delay. Lina took the keys and the evening counter opened."] call AFW_fnc_streetNote;
    ["cleared", "Evening handover completed; the service counter is open."] call AFW_fnc_logDuty;
};
if (_duty == "unavailable" || {_ticks >= ([300, 220] select (_status == "assigned"))}) exitWith {
    _street set [0, "deferred"];
    if (_status == "assigned" && {_duty != "unavailable"}) then {
        AFW_state set ["duty", "returning"];
        AFW_state set ["dutyMotion", [[],0]];
    };
    ["deferred", "La Rochelle duty desk", "The evening visit could not be completed. The counter stayed closed and the caretaker kept the keys."] call AFW_fnc_streetNote;
};
_street set [1, _ticks + 1];
