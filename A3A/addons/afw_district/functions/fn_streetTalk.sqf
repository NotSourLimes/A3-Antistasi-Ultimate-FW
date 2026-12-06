// The request is a player's conversation with a physically present contact.
params ["_operation", "_visitor"];
if (!isServer || {isRemoteExecuted}) exitWith { "" };
private _index = ["mika", "clinic", "shop"] find _operation;
if (_operation=="bookings") then {_index=2};
if (_index < 0) exitWith { "" };
private _id = ((AFW_profile get "streetRoles") # _index) # 0;
private _contact = AFW_objects getOrDefault [_id, objNull];
if (!alive _contact || {_visitor distance _contact > 9} || {!isNull objectParent _visitor}) exitWith {
    "Move closer to the named contact before speaking."
};

(AFw_state get "streetCase") params ["_status", "_ticks", "_area", "_savedTime"];
private _momea = (AFW_state get "momeaReceipt") param [1, ""];
private _known = _momea == "cleared";
private _p=AFW_state get "priorities";
if (_operation=="bookings" && {_p getOrDefault ["choice",""]!=""}) exitWith {
    private _motorPool=AFW_state get "serviceRun";
    if (count _motorPool==0) then {_motorPool=_p getOrDefault ["motorPool",createHashMap]};
    private _line=if (_momea in ["danger","interrupted"] || {_motorPool getOrDefault ["shopWithdrawn",false]}) then {
        if (AFW_state get "duty"!="station" || {count (["police"] call AFW_fnc_groupUnits)!=2} || {!canMove (AFW_objects getOrDefault [AFW_profile get "carId",objNull])}) then {"I asked for advice. The station says its pair is committed. Ask the receiving bay."}
        else {"I will not vouch for that van. Check the receiving bay yourself."}
    } else {
        if (_p get "yard"=="received") then {"I can book a workshop offroad again. The depot released the order."}
        else {"I tried to book an offroad. The workshop will not take the order until its spares arrive."}
    };
    _line=format ["%1 · Toma Ratu, Momea counter: %2",[daytime,"HH:MM"] call BIS_fnc_timeToString,_line];
    _p set ["residentNote",_line];
    _line
};
switch (_operation) do {
    case "mika": {
        if (_known) exitWith {"Mika Nali: I remember your work order. The duty crew cleared it and we kept the workshop open."};
        if (_momea in ["danger","interrupted"]) exitWith {"Mika Nali: The work order never got a peaceful clearance. I won't vouch for details I didn't see."};
        "Mika Nali: I'm at the workshop for today's utility job. Bring the papers to the marked roadside drop in daylight."
    };
    case "clinic": {
        if (_status == "opened") exitWith {localize "STR_AFW_R06_MOMEA_LINA_DONE"};
        if (_status == "deferred") exitWith {"Lina Varo: The evening service stayed closed. I remember holding the keys while Toma waited."};
        if (_status in ["queued","assigned"]) exitWith {"Lina Varo: The evening key handover is still waiting. I told the desk only what I saw at the clinic."};
        "Lina Varo: I keep the clinic keys. Toma is waiting for a quiet evening handover at the service counter."
    };
    case "shop": {
        switch (_status) do {
            case "opened": {localize "STR_AFW_R06_MOMEA_TOMA_DONE"};
            case "deferred": {localize "STR_AFW_R06_MOMEA_TOMA_WAIT"};
            case "queued": {localize "STR_AFW_R06_MOMEA_TOMA_QUEUE"};
            case "assigned": {"Toma Ratu: We're next. The same duty crew is coming to the evening counter."};
            default {
                if (!((AFW_state get "momea") in ["enquiry","resolved"])) exitWith {
                    "Toma Ratu: The counter is shut. Walk to Mika's work-order drop first, then come back and I'll register the evening request."
                };
                private _position = getPosATL _contact;
                private _area = [50 * round ((_position # 0) / 50), 50 * round ((_position # 1) / 50), 0];
                AFW_state set ["streetCase", ["queued", 0, _area, +date]];
                ["queued", "Toma Ratu", "The trader asked for the evening counter to reopen. The work-order enquiry has priority for the district's one crew."] call AFW_fnc_streetNote;
                ["account", "District desk (source withheld)", localize "STR_AFW_R06_MOMEA_SHIFT_ACCOUNT"] call AFW_fnc_streetNote;
                diag_log format ["[AFW] Station queue %1 received from %2 while duty %3 was %4.",
                    AFW_profile get "serviceCaseId", _id, AFW_state get "dutyCase", AFW_state get "duty"];
                "Toma Ratu: I've registered the evening service request. The work-order call gets the crew first. Check Open field tablet."
            };
        };
    };
    default {""};
}
