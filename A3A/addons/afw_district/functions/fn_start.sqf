if (!isServer || {isRemoteExecuted} || {AFW_startError != ""}) exitWith { false };

// Stable actor identities and their initial campaign assignments.
AFW_specs = AFW_profile get "actors";
private _transportId = AFW_profile get "transportId";
private _ids = keys AFW_specs;
private _missingClass = _ids findIf {
    !isClass (configFile >> "CfgVehicles" >> ((AFW_specs get _x) # 1))
};
if (_missingClass >= 0) exitWith {
    AFW_startError = format ["Missing district actor class %1.", (AFW_specs get (_ids # _missingClass)) # 1];
    false
};

private _new = (A3A_saveData get "startType") == "new";
private _anchors = if (_new) then { call AFW_fnc_anchors } else { createHashMap };
private _roster = createHashMap;
{
    if (_x == _transportId || {_x in (AFW_profile get "liaisonIds")} || {_x in (AFW_profile get "streetIds")}) then { continue };
    _y params ["_role", "_class", "_anchor", "_radius", "_bearing"];
    private _pos = _anchors getOrDefault [_anchor, [0, 0, 0]];
    if (_radius > 0) then { _pos = _pos getPos [_radius, _bearing] };
    private _dir = 0;
    if (_x == (AFW_profile get "carId")) then { _dir = _anchors getOrDefault ["stationHeading",_pos getDir (_anchors getOrDefault ["stationRoad", _pos])] };
    private _seat = switch (_x) do {
        case (AFW_profile get "driverId"): { "driver" };
        case (AFW_profile get "investigatorId"): { "cargo" };
        default { "" };
    };
    // Checkpoint fields are alive, ATL position, heading, overall damage, fuel and duty-car seat.
    _roster set [_x, [true, _pos, _dir, 0, 1, _seat, []]];
} forEach AFW_specs;

private _template = createHashMapFromArray [
    ["mode", "afw_district"], ["schema", 1], ["terrain", AFW_profile get "world"], ["rules", "0.2-pilot"],
    ["anchors", _anchors], ["roster", _roster], ["active", ""], ["revision", 0],
    ["momea", "offered"], ["caseId", AFW_profile get "caseId"], ["dutyId", AFW_profile get "dutyId"],
    ["report", []], ["duty", "station"], ["dutyMotion", [[], 0]], ["quietTime", 0], ["momeaReceipt", []],
    ["nasua", "offered"], ["yardId", AFW_profile get "yardId"], ["occupationId", AFW_profile get "occupationId"],
    ["occupationOrder", "contest"],
    ["alliedId", AFW_profile get "alliedId"], ["yardOwner", "coalition"], ["truck", "repairing"],
    ["repairTime", 0], ["holdTime", 0], ["pressure", 0], ["fightTime", 0], ["absence", 0],
    ["evacTime", 0], ["nasuaReceipt", []], ["endorsement", ""], ["danger", ""]
];
private _record = if (_new) then { _template } else { (missionNamespace getVariable ["AFW_loaded", []]) call AFW_fnc_cloneSave };
private _valid = _record isEqualType createHashMap && {
    (keys _template) findIf {!(_x in _record) || {!((_record get _x) isEqualType (_template get _x))}} == -1
} && {
    _record get "mode" == "afw_district" && {_record get "schema" == 1} &&
    {_record get "terrain" == (AFW_profile get "world")} && {_record get "rules" == "0.2-pilot"} &&
    {_record get "caseId" == (AFW_profile get "caseId")} && {_record get "yardId" == (AFW_profile get "yardId")} &&
    {_record get "dutyId" == (AFW_profile get "dutyId")} && {_record get "occupationId" == (AFW_profile get "occupationId")} && {_record get "alliedId" == (AFW_profile get "alliedId")} &&
    {_record get "active" in ["", "momea", "nasua", "road"]} &&
    {_record get "momea" in ["offered", "observe", "enquiry", "resolved"]} &&
    {_record get "duty" in ["station", "outbound", "delayed-outbound", "attending", "returning", "delayed-returning", "unavailable"]} &&
    {_record get "nasua" in ["offered", "muster", "contact", "evacuating", "resolved"]} &&
    {_record get "occupationOrder" in ["contest", "break-off"]} &&
    {_record get "yardOwner" in ["coalition", "occupation", "abandoned"]} &&
    {_record get "truck" in ["repairing", "available", "held", "lost"]} &&
    {(_record getOrDefault ["rescuedCrew", []]) isEqualType []} &&
    {((_record getOrDefault ["rescuedCrew", []]) - (AFW_profile get "mechanicIds")) isEqualTo []} &&
    {if (_record get "active" == "momea") then {_record get "momea" in ["observe", "enquiry", "resolved"]} else {_record get "momea" in ["offered", "resolved"]}} &&
    {if (_record get "active" == "nasua") then {_record get "nasua" in ["muster", "contact", "evacuating"]} else {_record get "nasua" in ["offered", "resolved"]}} &&
    {(_record get "dutyMotion") isEqualTypeParams [[], 0]} &&
    {(_record get "momea" == "resolved") == ((_record get "momeaReceipt") isEqualTypeParams ["", "", 0, ""])} &&
    {(_record get "nasua" == "resolved") == ((_record get "nasuaReceipt") isEqualTypeParams ["", "", 0, ""])}
};
if (_valid) then {
    private _storedAnchors = _record get "anchors";
    private _storedRoster = _record get "roster";
    private _storedDispatch = _record getOrDefault ["dispatch", []];
    private _isPosition = {
        _this isEqualType [] && {count _this in [2, 3]} && {_this findIf {!(_x isEqualType 0) || {!finite _x}} == -1}
            && {_this # 0 > 0} && {_this # 1 > 0} && {_this # 0 < worldSize} && {_this # 1 < worldSize}
    };
    _valid = (_storedDispatch isEqualTo [] || {
        _storedDispatch isEqualTypeParams ["", 0] && {_storedDispatch # 0 == (AFW_profile get "dispatchId")} &&
        {_storedDispatch # 1 >= 0} && {count (_record get "report") >= 4}
    }) && {["station", "stationRoad", "momea", "enquiryRoad", "yard", "staging", "refuge"] findIf {
        !((_storedAnchors getOrDefault [_x, []]) call _isPosition)
    } == -1} && {
        ((keys _roster) - (keys _storedRoster)) isEqualTo [] && {
            ((keys _storedRoster) - (keys AFW_specs)) isEqualTo [] && {
                (keys _storedRoster) findIf {
                    private _actor = _storedRoster get _x;
                    !(_actor isEqualTypeParams [true, [], 0, 0, 0, "", []]) || {!((_actor # 1) call _isPosition)}
                } == -1
            }
        }
    };
};
if (_valid) then {
    _valid = (_record getOrDefault ["districtTurn", []]) isEqualType [] &&
        {(_record getOrDefault ["districtDelay", 35]) isEqualType 0} &&
        {(_record getOrDefault ["supplierBay", []]) isEqualType []} &&
        {(_record getOrDefault ["transportCollected", false]) isEqualType true} &&
        {(_record getOrDefault ["liaison", createHashMap]) isEqualType createHashMap} &&
        {(_record getOrDefault ["recoveryPoint", []]) isEqualType []} && {[_record] call AFW_fnc_openLedger};
};
if (!_valid) exitWith {
    AFW_startError = [
        "The Future Warfare slot has a missing or incompatible district checkpoint. The saved slot has been retained.",
        "Could not resolve safe district anchors. See the server RPT."
    ] select _new;
    false
};

// Older station saves can contain a damaged but still serving car at the unverified berth.
// Check the parked footprint once. Keep damage, fuel, duty, seats and casualties.
if (!_new && {_record get "duty" == "station"}) then {
    private _sites=_record get "anchors";
    private _crewRoster=_record get "roster";
    private _carId=AFW_profile get "carId";
    private _carEntry=_crewRoster get _carId;
    if (!(_sites getOrDefault ["stationBerthR9",false]) && {_carEntry # 0} && {(_carEntry # 1) distance2D (_sites get "station") < 4} && {!("stationHeading" in _sites) || {!(([_carEntry # 1,_carEntry # 2] call AFW_fnc_bayGeometry) # 0)}}) then {
        private _parking=[_sites get "stationRoad",(AFW_specs get _carId) # 1,true] call AFW_fnc_pickupBay;
        if (_parking isNotEqualTo []) then {
            _sites set ["stationBerthR9",true]; _sites set ["station",_parking # 0]; _sites set ["stationHeading",_parking # 1];
            _carEntry set [1,_parking # 0]; _carEntry set [2,_parking # 1];
            {private _entry=_crewRoster get (AFW_profile get _x); if (_entry # 5 != "") then {_entry set [1,_parking # 0]}} forEach ["driverId","investigatorId"];
        };
    };
};
_record getOrDefault ["liaison", createHashMap, true];
_record getOrDefault ["recoveryPoint", [], true];
_record getOrDefault ["repairState", "", true];
_record getOrDefault ["saveSerial", 0, true];
_record getOrDefault ["streetCase", ["offered",0,[],[]], true];
_record getOrDefault ["streetAttendTicks", 0, true];
_record getOrDefault ["streetSites", [], true];
_record getOrDefault ["dutyCase", _record get "caseId", true];
_record getOrDefault ["districtTurn", [], true];
_record getOrDefault ["districtDelay", 35, true];
_record getOrDefault ["transportCollected", false, true];
_record getOrDefault ["supplierRecovering", false, true];
_record getOrDefault ["supplierBay", (((_record get "roster") getOrDefault [_transportId, []]) param [1, []]), true];
private _set = ["vanilla","rhsusaf"] select (_new && {missionNamespace getVariable ["AFW_EquipmentSet",0] isEqualTo 2});
_record getOrDefault ["equipmentSet",[_set,1],true];
missionNamespace setVariable ["AFW_equipmentId",(_record get "equipmentSet") # 0,true];
AFW_fieldIssue = call AFW_fnc_fieldIssue; publicVariable "AFW_fieldIssue";
(AFW_specs get (AFW_profile get "carId")) set [1,AFW_fieldIssue # 3];
diag_log format ["[AFW R10] Field issue %1",AFW_fieldIssue];
_record getOrDefault ["resistanceFund",0,true];
_record getOrDefault ["resistanceLedger",createHashMap,true];
_record getOrDefault ["serviceRun",createHashMap,true];
AFW_prioritySites = [AFW_profile getOrDefault ["priorityStops",createHashMap],_record get "anchors",AFW_profile get "campaignDistricts"] call AFW_fnc_prioritySites;
// Vans unload on the connected road at each service. Couriers use the actual field sites.
AFW_priorityRoadStops = createHashMap;
if (count AFW_prioritySites == 4) then {
    {
        _x params ["_district","_anchor"];
        private _point = AFW_prioritySites get _anchor;
        private _nearest = objNull;
        {
            if (roadsConnectedTo _x isNotEqualTo [] && {isNull _nearest || {_x distance2D _point < _nearest distance2D _point}}) then {_nearest = _x};
        } forEach (_point nearRoads 300);
        if (!isNull _nearest) then {AFW_priorityRoadStops set [_district,getPosATL _nearest]};
    } forEach (AFW_profile get "motorStops");
};
private _dispatchBook=_record getOrDefault ["priorities",createHashMap,true];
if (_dispatchBook getOrDefault ["choice",""]!="") then {
    diag_log format ["[AFW] Restored district dispatch | choice %1 | motor %2 to %3 | field %4, %5 | workshop %6 | clinic %7",
        _dispatchBook get "choice",_dispatchBook get "motor",_dispatchBook get "destination",_dispatchBook get "field",
        _dispatchBook get "leg",_dispatchBook get "yard",_dispatchBook get "clinic"];
};
AFW_serviceObjects = createHashMap;
AFW_state = _record;
AFW_reliefObjects=createHashMap;
AFW_reliefGroups=createHashMap;
AFW_shiftLocal=createHashMap;
_record getOrDefault ["shift",createHashMap,true];
_record getOrDefault ["fieldKit",createHashMapFromArray [["state","store"],["holder",""],["position",[]],["heading",0]],true];
_record getOrDefault ["balloon",createHashMapFromArray [["id","BAL-01"],["state","store"],["holder",""],["position",[]],["remaining",360],["deployment",0]],true];
_record getOrDefault ["shiftHistory",createHashMap,true];
_record getOrDefault ["watchInbox",createHashMap,true];
_record getOrDefault ["fieldClock",0,true];
_record getOrDefault ["loanBook",createHashMap,true];
_record getOrDefault ["fieldReports",createHashMap,true];
[_record] call AFW_fnc_civilArchive;
AFW_roadObjects=createHashMap;
AFW_roadGroups=createHashMap;
_record getOrDefault ["roadDuty",createHashMap,true];
AFW_overdueObjects = createHashMap;
AFW_overdueTargets = [];
publicVariable "AFW_overdueTargets";
_record getOrDefault ["overdue",createHashMapFromArray [
    ["id","NAS-COL-01"],["stage","offered"],["station",""],["people",createHashMap],
    ["reports",[]],["receipt",""],["lastSeen",[]]
],true];
AFW_loaded = nil;
AFW_objects = createHashMap;
AFW_state = call AFW_fnc_checkpoint;
if !("rescuedCrew" in AFW_state) then {
    // Earlier checkpoints only recorded the result and actor positions.
    private _rescued = [];
    if (((AFW_state get "nasuaReceipt") param [1, ""]) == "rescued") then {
        private _refuge = (AFW_state get "anchors") get "refuge";
        private _savedRoster = AFW_state get "roster";
        _rescued = (AFW_profile get "mechanicIds") select {
            private _actor = _savedRoster get _x;
            (_actor # 0) && {(_actor # 1) distance2D _refuge < 32}
        };
    };
    AFW_state set ["rescuedCrew", _rescued];
};
if !("dispatch" in AFW_state) then {
    // Legacy reports only earn a summary when their phase or receipt establishes a real dispatch.
    private _dispatched = AFW_state get "report" isNotEqualTo [] && {
        AFW_state get "momea" == "enquiry" ||
        {((AFW_state get "momeaReceipt") param [1, ""]) in ["cleared", "danger"]}
    };
    AFW_state set ["dispatch", [[], [(AFW_profile get "dispatchId"), 0]] select _dispatched];
};
private _layout = AFW_state get "anchors";
private _resident = _layout get "momea";
AFW_workPoint = _resident getPos [9, _resident getDir (_layout get "enquiryRoad")];
call AFW_fnc_streetInit;
AFW_groups = createHashMap;
AFW_issuedOrders = createHashMap;
AFW_resumePending = [];
if (!_new && {AFW_state get "nasua" in ["contact", "evacuating"]}) then {
    AFW_resumePending pushBack "nasua";
    AFW_state set ["repairState", "restore"];
};
if (!_new && {AFW_state get "duty" in ["outbound", "delayed-outbound", "attending", "returning", "delayed-returning"]}) then {
    AFW_resumePending pushBack "momea";
};
if !(call AFW_fnc_campaignInit) exitWith {
    AFW_startError = "The selected slot has an incompatible strategic campaign record. The save has been retained.";
    false
};
AFW_stockExcluded = (markersX + milAdministrationsX) select {
    private _pos = markerPos _x;
    _x != "Synd_HQ" && {AFW_towns findIf {markerPos _x distance2D _pos < 650} >= 0}
};

AFW_stockExcluded append (AFW_campaignWorld apply {_x # 3});

diag_log format ["[AFW] Build AFW-R20 | campaign %1 | setup %2 | world %3 | hosted %4", A3A_saveTarget # 1, A3A_saveData get "startType", worldName, !isDedicated];
diag_log format ["[AFW] %1 district. Anchors %2. Case %3 / %4. Yard %5 / %6 / %7. Active %8.",
    ["Restored", "Opened"] select _new, AFW_state get "anchors", AFW_state get "caseId", AFW_state get "dutyId",
    AFW_state get "yardId", AFW_state get "occupationId", AFW_state get "alliedId", AFW_state get "active"];

call AFW_fnc_materialize;
call AFW_fnc_workSite;
call AFW_fnc_orders;
if (!_new) then {
    ["restored", A3A_saveTarget # 1, AFW_state] call AFW_fnc_logCheckpoint;
    ["restored", AFW_state, A3A_saveTarget # 1] call AFW_fnc_logNasua;
    if (AFW_state get "nasua" != "offered") then {
        private _entities = allUnits + vehicles;
        private _projection = ([AFW_profile get "offroadId"] + (AFW_profile get "mechanicIds")) apply {
            private _id = _x;
            [_id, {_x getVariable ["AFW_actorId", ""] == _id} count _entities]
        };
        diag_log format ["[AFW] Nasua restored actor counts %1.", _projection];
    };
};
call AFW_fnc_publish;
[] spawn {
    waitUntil { sleep 1; missionNamespace getVariable ["serverInitDone", false] };
    while {true} do {
        // Requests, actor checkpointing and each simulation tick are unscheduled.
        isNil { call AFW_fnc_step };
        sleep 1;
    };
};
true
