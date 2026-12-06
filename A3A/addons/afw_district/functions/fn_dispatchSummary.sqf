params ["_record"];
private _dispatch = _record getOrDefault ["dispatch", []];
if (_dispatch isEqualTo []) exitWith { ["empty"] };
if (_dispatch # 1 > 0) exitWith { ["waiting"] };

private _report = _record get "report";
private _phase = _record get "momea";
private _state = switch ((_record get "momeaReceipt") param [1, ""]) do {
    case "cleared": {"Enquiry cleared"};
    case "danger": {"Enquiry ended after observed danger"};
    case "interrupted": {"Duty interrupted"};
    default {
        switch (_record get "duty") do {
            case "delayed-outbound": {"Crew delayed en route"};
            case "attending": {"Crew at the work area"};
            default {["Awaiting enquiry", "Crew en route"] select (_phase == "enquiry")};
        }
    };
};
private _notes = _record get "liaison";
private _updates = (["arrival", "clearance"] apply { (_record get "caseId") + "-" + _x })
    select {_x in _notes};
["received", _report # 3, _report # 0, _report # 1, _state,
    AFW_profile get "stationName", AFW_profile get "enquiryName", _updates apply {_notes get _x}]
