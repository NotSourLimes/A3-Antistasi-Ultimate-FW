params ["_event", "_record", "_campaignId"];
if (_record get "nasua" == "offered") exitWith {};

private _roster = _record get "roster";
private _vehicle = _roster get (AFW_profile get "offroadId");
diag_log format [
    "[AFW] Nasua %1 | campaign %2 | phase %3 | yard %4 | offroad %5, alive %6, fuel %7 | rescued %8 | receipt %9 | balance %10",
    _event, _campaignId, _record get "nasua", _record get "yardOwner", _record get "truck",
    _vehicle # 0, _vehicle # 4, _record getOrDefault ["rescuedCrew", []], _record get "nasuaReceipt", _record get "balance"
];
