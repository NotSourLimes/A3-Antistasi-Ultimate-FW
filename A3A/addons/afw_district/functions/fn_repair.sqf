if (!isServer || {isRemoteExecuted}) exitWith {};

// The fight owns repair eligibility. Security and workshop work are independent.
params ["_threat"];
private _yard = (AFW_state get "anchors") get "yard";
private _truck = AFW_objects getOrDefault [AFW_profile get "offroadId", objNull];
private _crew = (AFW_profile get "mechanicIds") apply {AFW_objects getOrDefault [_x, objNull]};
private _living = _crew select {alive _x};
private _mobile = _living select {
    lifeState _x != "INCAPACITATED" && {!(_x getVariable ["incapacitated", false])} &&
    {!(_x getVariable ["ACE_isUnconscious", false])} && {canMove _x}
};
private _workers = _mobile select {_x distance2D _yard < 32};
private _progress = AFW_state get "repairTime";
private _reason = switch (true) do {
    case (!alive _truck): {"truck lost"};
    case (_progress >= 75): {"complete"};
    case (_living isEqualTo []): {"crew lost"};
    case (_mobile isEqualTo []): {"crew incapacitated"};
    case (_workers isNotEqualTo []): {"working"};
    default {"mechanic outside yard"};
};
if (_reason == "working") then {
    _progress = _progress + 1;
    AFW_state set ["repairTime", _progress];
    if (_progress == 75) then { _reason = "complete" };
};
private _commandAt = AFW_issuedOrders getOrDefault ["crewRegroupAt", -1];
if (_reason == "mechanic outside yard" && {!_threat} && {diag_tickTime >= _commandAt}) then {
    {
        if (local _x) then {
            _x allowFleeing 0;
            _x doMove (_yard getPos [7, 180]);
        };
    } forEach _mobile;
    AFW_issuedOrders set ["crewRegroupAt", diag_tickTime + 15];
};
private _last = AFW_issuedOrders getOrDefault ["repairState", ""];
if (_last != _reason || {_reason == "working" && {_progress mod 15 == 0}}) then {
    private _details = _living apply {[_x getVariable ["AFW_actorId", ""], lifeState _x, round (_x distance2D _yard), owner _x, simulationEnabled _x]};
    diag_log format ["[AFW] Repair %1 | %2 -> %3 | %4/75 | crew %5 | contest %6 | fight tick %7",
        AFW_state get "yardId", _last, _reason, _progress, _details, _threat, AFW_state get "fightTime"];
    AFW_issuedOrders set ["repairState", _reason];
};
AFW_state set ["repairState", _reason];
