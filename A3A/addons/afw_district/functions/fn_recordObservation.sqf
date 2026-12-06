// The authored event is consumed once. Only a station dispatch queues an inbox summary.
if (!isServer || {isRemoteExecuted}) exitWith { false };
params ["_event", "_kind", "_position", "_time", "_quality"];
if (_event != (AFW_profile get "observationId") || {_kind != "workOrderDrop"} || {!(_quality in ["clear", "vague"])} ||
    {AFW_state get "active" != "momea"} || {AFW_state get "momea" != "observe"} ||
    {AFW_state get "report" isNotEqualTo []}) exitWith { false };

private _area = [50 * round ((_position # 0) / 50), 50 * round ((_position # 1) / 50), 0];
private _message = [
    "A resident saw someone deliver papers at the roadside work point.",
    "A resident noticed activity near the work point and could not make out the details."
] select (_quality == "vague");
AFW_state set ["report", [_area, _message, (AFW_profile get "residentId"), _time, _quality, _event]];
diag_log format ["[AFW] %1 observed %2 | %3 | area %4.", AFW_profile get "enquiryName", _event, _quality, _area];

if (AFW_state get "duty" != "station") exitWith {
    ["momea", "interrupted", "The resident reported the work, but the station could not send its assigned crew."] call AFW_fnc_settle;
    true
};
AFW_state set ["momea", "enquiry"];
AFW_state set ["duty", "outbound"];
AFW_state set ["dutyCase", AFW_state get "caseId"];
AFW_state set ["dutyMotion", [[], 0]];
AFW_state set ["dispatch", [(AFW_profile get "dispatchId"), 12]];
["dispatched", str _area] call AFW_fnc_logDuty;
true
