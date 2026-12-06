// Stable duty, case, car and crew IDs make the listen-host RPT sufficient for a solo run.
params ["_event", ["_detail", ""]];
private _crew = ["police"] call AFW_fnc_groupUnits;
private _ids = _crew apply { _x getVariable ["AFW_actorId", ""] };
diag_log format ["[AFW] Duty %1 | Case %2 | Vehicle %3 | Crew %4 | %5 | %6",
    AFW_state get "dutyId", AFW_state getOrDefault ["dutyCase", AFW_state get "caseId"], AFW_profile get "carId", _ids, _event, _detail];
