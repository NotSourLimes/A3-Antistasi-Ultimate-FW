// District posts answer to this command. The political mandate alone releases nobody.
params ["_players"];
if (!isServer || {isRemoteExecuted} || {_players isEqualTo []}) exitWith {};
private _campaign = AFW_state get "campaign";
private _districts = _campaign get "districts";
private _command = _campaign getOrDefault ["withdrawal",createHashMapFromArray [
    ["phase","pending"],["note","District desk: The posts still answer to occupation command."],["receipts",createHashMap]
],true];
private _run = AFW_state getOrDefault ["serviceRun",createHashMap];
private _truckLost = (_run getOrDefault ["phase",""]) in ["disabled","abandoned"];
private _mandate = (_campaign get "assembly") get "status" == "mandate";
if (_command get "phase" == "pending") then {
    private _vacated = 0;
    private _effective = 0;
    private _losses = 0;
    private _terms = 0;
    {
        private _post = values (_y get "post");
        _losses = _losses + (_y getOrDefault ["replacedLosses",0]) + ({_x # 0 == "lost"} count _post);
        if (_y get "status" != "operating") then {_vacated = _vacated + 1} else {
            if (({_x # 0 == "fit"} count _post) >= 7) then {_effective = _effective + 1};
        };
        if (_y get "terms") then {_terms = _terms + 1};
    } forEach _districts;
    private _reason = "";
    if (_mandate && {_vacated >= 2} && {_terms >= 2} && {_effective == 0 || {_terms == count _districts}}) then {
        _reason = "The councils secured safe passage and the assembly recognised their handover.";
    };
    if (_losses >= 6 && {_effective <= 2} && {_vacated >= 1} && {_truckLost} &&
        {AFW_state get "nasuaReceipt" isNotEqualTo []} && {_campaign get "reserve" <= 4}) then {
        _reason = "The posts lost their road transport and cannot replace the people lost on field duties.";
    };
    if (_reason != "") then {
        _command set ["phase","ordered"];
        _command set ["note","District desk: The district command has ordered its remaining formations off Tanoa. " + _reason];
        {if (_y get "status" == "operating") then {
            _y set ["status","withdrawing"]; _y set ["successor","district caretaker"];
            _y set ["reason","The district command ordered this post to assemble for departure."];
        }} forEach _districts;
        ["districts","command","pending","ordered",_reason] call AFW_fnc_campaignLog;
    };
};
private _observers = _players + (allPlayers - entities "HeadlessClient_F");
call AFW_fnc_departureSnapshot;
{
    private _d = _districts get (_x # 0);
    if (_d get "status" == "operating") then {continue};
    // R8 already awarded this post to a council. Unknown onward movements stay unknown.
    if (_d get "status" == "civilian handover" && {!("departure" in _d)}) then {
        _d set ["departure",createHashMapFromArray [["phase","legacy handover"],["people",createHashMap]]];
    };
    [_x,_d,_command,_observers] call AFW_fnc_departureDuty;
} forEach AFW_campaignWorld;
if (_command get "phase" == "ordered" && {(values _districts) findIf {
    !(((_x getOrDefault ["departure",createHashMap]) getOrDefault ["phase",""]) in ["released","legacy handover"])
} < 0}) then {
    private _audit = call AFW_fnc_withdrawalAudit;
    _command set ["phase","district departures closed"];
    _command set ["note","Assembly registrar: The district posts have closed. We cannot confirm that the occupation has left the island."];
    ["districts","command","ordered","district departures closed",_audit] call AFW_fnc_campaignLog;
};
