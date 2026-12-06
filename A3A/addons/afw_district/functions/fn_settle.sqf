// Called only by the server inside a simulation tick or a validated request.
if (!isServer || {isRemoteExecuted}) exitWith { [] };

params ["_job", "_outcome", "_reason"];
private _key = _job + "Receipt";
private _receipt = AFW_state get _key;
if (_receipt isNotEqualTo []) exitWith { _receipt };
if (AFW_state get "active" != _job) exitWith { [] };

private _amount = 0;
private _id = "";
if (_job == "momea") then {
    _id = AFW_state get "caseId";
    if (_outcome == "cleared") then { _amount = 40 };
    [_outcome, _reason] call AFW_fnc_logDuty;
    if (_outcome == "cleared") then { ["clearance"] call AFW_fnc_liaison };
    if (AFW_state get "duty" in ["attending", "outbound", "delayed-outbound"]) then {
        AFW_state set ["duty", "returning"];
        AFW_state set ["dutyMotion", [[], 0]];
    };
} else {
    _id = AFW_state get "yardId";
    private _truck = AFW_objects getOrDefault [(AFW_profile get "offroadId"), objNull];
    private _occupiers = ["occupation"] call AFW_fnc_groupUnits;
    if (_outcome == "held") then {
        _amount = 150;
        AFW_state set ["occupationOrder", "break-off"];
        AFW_state set ["endorsement", format ["%1 backs the coalition yard", AFW_profile get "workshopName"]];
        AFW_state set ["yardOwner", "coalition"];
        AFW_state set ["truck", "available"];
        // The truck cannot acquire a player driver until its contract has settled.
        _truck setDamage 0;
        _truck setFuel 1;
        _truck lock 0;
    } else {
        if (_outcome == "rescued") then {
            _amount = 75;
            AFW_state set ["rescuedCrew", (call AFW_fnc_refugeCrew) apply { _x getVariable "AFW_actorId" }];
        };
        private _occupation = _occupiers isNotEqualTo [];
        AFW_state set ["yardOwner", ["abandoned", "occupation"] select _occupation];
        AFW_state set ["truck", ["lost", "held"] select (_occupation && {alive _truck})];
        if (alive _truck) then {
            _truck lock 2;
            _truck setFuel 0;
        };
    };
};

_receipt = [_id + "-R1", _outcome, _amount, _reason];
AFW_state set [_key, _receipt];
AFW_state set [_job, "resolved"];
AFW_state set ["active", ""];
[_receipt # 0, _amount, _outcome] call AFW_fnc_postCredits;
diag_log format ["[AFW] Receipt %1. Balance %2.", _receipt, AFW_state get "balance"];
call AFW_fnc_orders;
call AFW_fnc_publish;
_receipt
