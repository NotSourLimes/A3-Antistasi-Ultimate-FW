// A report is earned only by a real dispatch with a contributing named witness.
params ["_event"];
if (!isServer || {isRemoteExecuted}) exitWith {};
private _report = AFW_state get "report";
private _dispatch = AFW_state get "dispatch";
if (count _report < 6 || {_report # 2 != (AFW_profile get "residentId")} ||
    {_dispatch isEqualTo []} || {_dispatch # 0 != (AFW_profile get "dispatchId")}) exitWith {};

private _id = (AFW_state get "caseId") + "-" + _event;
private _notes = AFW_state get "liaison";
if (_id in _notes) exitWith {};
private _source = "";
private _body = "";
if (_event == "arrival" && {"supplier-relay" in (AFW_state get "ledger")}) then {
    _source = (AFW_profile get "stationName") + " station relay";
    _body = "The rostered duty car reached the work area. You can show the investigator your work order.";
};
if (_event == "clearance") then {
    _source = (AFW_specs get (AFW_profile get "residentId")) # 5;
    _body = "I saw the work go ahead after the officers cleared the enquiry. I can vouch for this delivery.";
};
if (_source == "") exitWith {};
_notes set [_id, [_source, +date, +(_report # 0), _body]];
diag_log format ["[AFW] Field inbox filed %1 for %2 | source %3.", _id, AFW_state get "caseId", _source];
