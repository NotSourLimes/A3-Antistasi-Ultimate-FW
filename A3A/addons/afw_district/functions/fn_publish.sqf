// The board shares only contract information. It omits actual witness identity, car location and military positions.
if (!isServer || {isRemoteExecuted}) exitWith {};

private _anchors = AFW_state get "anchors";
private _report = AFW_state get "report";
private _repair = ((AFW_profile get "mechanicIds") select {
    private _actor = AFW_objects getOrDefault [_x, objNull];
    alive _actor || {isNull _actor && {!(_x in AFW_objects)} && {((AFW_state get "roster") get _x) # 0}}
}) apply {(AFW_specs get _x) # 5};
private _dispatchReady = ((AFW_state get "dispatch") param [1, -1]) == 0;
private _ledger = AFW_state get "ledger";
private _transportId = AFW_profile get "transportId";
private _transport = AFW_objects getOrDefault [_transportId, objNull];
private _prices = AFW_profile get "prices";
private _canRecover = call AFW_fnc_supplyFault;
private _transportStatus = switch (true) do {
    case (_canRecover): {"stranded at delivery bay"};
    case ("refund-transport" in _ledger): { "refunded" };
    case ("supplier-transport" in _ledger && {!(AFW_state get "transportDelivered")}): {"pending"};
    case (alive _transport && {!canMove _transport || {locked _transport >= 2} || {fuel _transport <= 0}}): {"unavailable"};
    case (alive _transport && {AFW_state get "transportCollected"}): {"collected"};
    case (alive _transport): {"ready at pickup"};
    case (AFW_state get "transportDelivered" && {!(_transportId in AFW_objects)} &&
        {((AFW_state get "roster") get _transportId) # 0}): {"unavailable"};
    case (AFW_state get "transportDelivered"): {"lost"};
    case ("supplier-transport" in _ledger): { "pending" };
    default { "available" };
};
private _recovery = [];
if (AFW_state get "balance" < (_prices # 0) && {AFW_state get "active" == ""} && {!("recovery-cache" in _ledger)}
    && {missionNamespace getVariable ["serverInitDone", false]} && {!isNil "mapX"}) then {
    _recovery = AFW_state get "recoveryPoint";
    if (_recovery isEqualTo []) then {
        private _hq = getPosATL mapX;
        {
            private _pos = (_hq getPos [50, _x]) findEmptyPosition [0, 12, "Land_PaperBox_closed_F"];
            if (_pos isNotEqualTo [] && {!surfaceIsWater _pos}) exitWith { _recovery = _pos };
        } forEach [0, 90, 180, 270];
        if (_recovery isEqualTo []) then { _recovery = _hq };
        AFW_state set ["recoveryPoint", _recovery];
    };
};
private _bay = AFW_state get "supplierBay";
if (_transportStatus == "available" && {!isNil "mapX"}) then {
    private _hq = getPosATL mapX;
    private _quote = AFW_issuedOrders getOrDefault ["supplierQuote", [[], []]];
    if ((_quote # 0) isEqualTo [] || {_hq distance2D (_quote # 0) > 3}) then {
        _quote = [_hq, [_hq, (AFW_specs get _transportId) # 1, false] call AFW_fnc_pickupBay];
        AFW_issuedOrders set ["supplierQuote", _quote];
    };
    _bay = (_quote # 1) param [0, []];
};
private _delivery = if (alive _transport) then {
    private _pos = getPosATL _transport;
    if (AFW_state get "transportCollected") then { [5 * round ((_pos # 0) / 5), 5 * round ((_pos # 1) / 5), 0] } else {_pos}
} else {
    if (_transportStatus in ["pending", "unavailable"]) then {_bay} else {[]}
};
private _history = (keys _ledger) apply {[_x] + (_ledger get _x)};
_history sort true;

private _turn = AFW_state get "districtTurn";
private _deskCount = parseNumber _dispatchReady + count (AFW_state get "liaison") + parseNumber (_turn isNotEqualTo []);
private _campaign = AFW_state get "campaign";
private _activeField = _campaign get "active";
private _depotReceipt = (_campaign get "closed") getOrDefault [((AFW_campaignWorld # 2) # 0) + "-depot",[]];
private _depotActive = (_activeField getOrDefault ["kind",""]) == "depot";
private _urgentDepot = if (_depotActive && {_activeField get "stage" == "field" || {_activeField get "stage" == "escort" && {_activeField getOrDefault ["departed",false]}}}) then {_activeField get "position"} else {[]};
private _strategy = call AFW_fnc_campaignView;
private _northOperating = (((_campaign get "districts") get ((AFW_campaignWorld # 0) # 0)) get "status") == "operating";
private _run=AFW_state get "serviceRun";
private _view = createHashMapFromArray [
    ["servicePhase",_run getOrDefault ["phase",""]],["serviceAssigned",_run getOrDefault ["assignment",""]],
    ["clinicPaid","clinic-transport" in (AFW_state get "resistanceLedger")],["contributed","north-clinic-contribution" in _ledger],["resistanceFund",AFW_state get "resistanceFund"],
    ["postNews",_campaign getOrDefault ["postNews",""]],["fieldRoute",call AFW_fnc_fieldRoute], ["depotActive",_depotActive], ["depotReport",_depotReceipt param [4,""]], ["depotUrgent",_urgentDepot], ["campaign",_strategy], ["campaignBusy",(_strategy # 3) != ""],["northOperating",_northOperating],
    ["deskCount", _deskCount + (_campaign get "review") + ((_campaign get "assembly") getOrDefault ["bulletin",0])], ["districtDesk", _turn param [1, []]],
    ["streetStatus", (AFW_state get "streetCase") # 0], ["streetSites", +(AFW_state get "streetSites")],
    ["streetLate", daytime >= 17 || {daytime < 6} || {(AFW_state get "streetCase") # 0 != "offered"}],
    ["stationName", AFW_profile get "stationName"], ["enquiryName", AFW_profile get "enquiryName"],
    ["workshopName", AFW_profile get "workshopName"],
    ["relayOrdered", "supplier-relay" in _ledger], ["transportStatus", _transportStatus],
    ["delivery", _delivery], ["supplierBay", _bay], ["prices", +_prices], ["transportId", _transportId],
    ["recoverTransport", _canRecover], ["supplierRecovering", AFW_state get "supplierRecovering"],
    ["transportPayment", -((_ledger getOrDefault ["supplier-transport", [0]]) # 0)],
    ["history", _history], ["lastTxn", AFW_state getOrDefault ["lastTxn", []]],
    ["recovery", _recovery], ["liaisonCount", count (AFW_state get "liaison")],
    ["active", AFW_state get "active"], ["momea", AFW_state get "momea"], ["nasua", AFW_state get "nasua"],
    ["duty", AFW_state get "duty"], ["momeaReceipt", +(AFW_state get "momeaReceipt")],
    ["nasuaReceipt", +(AFW_state get "nasuaReceipt")], ["balance", AFW_state get "balance"],
    ["yardOwner", AFW_state get "yardOwner"], ["truck", AFW_state get "truck"], ["crew", _repair],
    ["endorsement", AFW_state get "endorsement"], ["report", _report param [0, []]],
    ["station", +(_anchors get "station")], ["momeaArea", +(_anchors get "enquiryRoad")],
    ["momeaWork", +AFW_workPoint],
    ["dispatchReady", _dispatchReady],
    ["yard", +(_anchors get "yard")], ["refuge", +(_anchors get "refuge")],
    ["rescuedCrew", (AFW_state get "rescuedCrew") apply {(AFW_specs get _x) # 5}],
    ["crewAtRefuge", if (AFW_state get "nasua" == "evacuating") then {count (call AFW_fnc_refugeCrew)} else {0}],
    ["evacRemaining", 150 - (AFW_state get "evacTime")],
    ["resumeNasua", "nasua" in AFW_resumePending], ["resumeMomea", "momea" in AFW_resumePending],
    ["repairState", AFW_state get "repairState"], ["repairTime", AFW_state get "repairTime"], ["holdTime", AFW_state get "holdTime"], ["secure", AFW_state get "holdTime" >= 28]
];
// Both native surfaces consume this one report. Civil contacts know their own pump and desk.
private _cue = [];
private _sites = AFW_campaignWorld # 2 # 5;
if (_depotActive) then {
    private _stage = _activeField get "stage";
    private _place = if (_stage in ["briefed","evacuating"]) then {_sites get "refuge"} else {_sites get "meeting"};
    private _message = (_view get "fieldRoute") # 3;
    _cue = ["Fuel depot",_message,if (_stage == "field") then {_activeField getOrDefault ["depotWork",0]} else {-1},
        [14,32] select (_activeField getOrDefault ["mode",""] == "armed"),_activeField getOrDefault ["workAt",_activeField getOrDefault ["fieldAt",[]]],"Ouméré depot crew",_place,false];
};
if (_depotReceipt isNotEqualTo []) then {
    _view set ["depotAfter",[_depotReceipt # 4,_depotReceipt # 5,((_campaign get "districts") get "east") get "reason",_sites get "meeting"]];
    private _route = _view get "fieldRoute";
    if (_cue isEqualTo [] && {_depotReceipt # 3 == "operating"} && {_route # 0 isEqualTo (AFW_campaignWorld # 2 # 4)}) then {
        _cue = ["Clinic pump running",_route # 3,-1,0,_depotReceipt # 5,"Ouméré depot crew",_sites get "meeting",true];
        _view set ["postDestination",_route # 0];
    };
};
if (AFW_state get "active" == "nasua" && {AFW_state get "nasua" == "contact"}) then {
    _cue = ["Nasua workshop",[_view] call AFW_fnc_repairText,_view get "repairTime",75,[],"Repair crew",_view get "yard",false];
};
private _freight=call AFW_fnc_priorityView;
_view set ["priorities",_freight];
private _lantern=(_campaign get "teams") get "Lantern Liaison";
_view set ["dispatchVanFree",_lantern # 0=="" && {_lantern # 2==""} && {_turn isEqualTo []}];
_view set ["pumpOperating",(_depotReceipt param [3,""])=="operating"];
_view set ["bookingContact",(AFW_profile get "streetIds") # 1];
if (_freight isNotEqualTo [] && {_freight # 0!=""}) then {
    if (_transportStatus=="available" && {_freight # 5!="received"}) then {_view set ["transportStatus","waiting for Nasua spares"]};
    private _route=_freight # 3;
    if (_route isNotEqualTo [] && {_route isEqualTo (_view get "fieldRoute")}) then {
        _cue=[_route # 2,_route # 3,-1,0,[],"District dispatch",_route # 0,false];
    };
};
private _overdue=call AFW_fnc_overdueView;
_view set ["overdue",_overdue];
if ((_overdue # 1) isNotEqualTo []) then {_view set ["campaignBusy",true]};
if ((_overdue # 1) isNotEqualTo []) then {
    private _r=_overdue # 1;
    _cue=[_r # 2,_r # 3,-1,0,[],"Nasua collection book",_r # 0,false];
};
private _road=call AFW_fnc_roadView;
_view set ["roadDuty",_road];
private _roadRoute=_road param [2,[]];
if (_roadRoute isNotEqualTo []) then {
    _cue=[_roadRoute # 2,_roadRoute # 3,-1,0,[],"Sela Manu",_roadRoute # 0,false];
};
private _shift=AFW_state get "shift";private _aid=_shift getOrDefault ["watchAid",createHashMap];
private _nearHelp=[];
if (_shift getOrDefault ["contactStarted",false] && {(_aid getOrDefault ["stage",""]) in ["","abandoned","walking"]}) then {
    {private _u=AFW_reliefObjects getOrDefault [_x,objNull];if ((_aid getOrDefault ["stage",""]!="walking" || {_aid get "id"==_x}) && {alive _u} && {canMove _u} && {damage _u>=0.46} && {lifeState _u!="INCAPACITATED"}) then {_nearHelp pushBack _u}} forEach (_shift getOrDefault ["allies",[]]);
};
_view set ["turningSite",_overdue # 4];
_view set ["turningBook",if (_shift getOrDefault ["phase",""]=="closed" && {_shift getOrDefault ["next",""] in ["paired road patrol","patrol held for lack of crew"]}) then {AFW_shiftLocal getOrDefault ["truck",objNull]} else {objNull}];
_view set ["watchMinute",floor ((AFW_state getOrDefault ["fieldClock",0])/60)];
_view set ["watchWounded",_nearHelp];_view set ["watchEscort",_aid getOrDefault ["stage",""]];
private _kit=AFW_state get "fieldKit";
_view set ["camera",[_kit get "state",_kit get "holder",+(_kit get "position")]];
private _notes=AFW_state get "fieldReports";private _keys=(keys _notes) select {_x find "loan-"!=0 && {_x find "watch-reply/loan-"!=0}};_keys sort true;
private _balloon=AFW_state get "balloon";
_view set ["balloon",[_balloon get "state",_balloon get "holder",+(_balloon get "position"),ceil ((_balloon get "remaining")/10)*10]];
_view set ["shareable",(_keys select {_x find "duty-car"<0 && {(_notes get _x) # 0 in ["PMC map note","PMC eyewitness","Tethered balloon 01","Field camera 01","Roadside resident"]}}) apply {[_x,(_notes get _x) select [0,4]]}];
_view set ["fieldReports",_keys apply {+(_notes get _x)}];
_view set ["deskCount",(_view get "deskCount")+count _notes];
_view set ["workCue",_cue];
if (_view isEqualTo (missionNamespace getVariable ["AFW_lastView", createHashMap])) exitWith {};
AFW_lastView = _view;
private _revision = (AFW_state get "revision") + 1;
AFW_state set ["revision", _revision];
missionNamespace setVariable ["AFW_board", [_revision, _view], true];
