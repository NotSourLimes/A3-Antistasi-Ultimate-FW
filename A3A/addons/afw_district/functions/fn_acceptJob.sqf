// Shared by the opening contract and the district dispatch. Caller validates the HQ visitor.
params ["_job"];
private _campaign = AFW_state get "campaign";
if (!isServer || {isRemoteExecuted} || {!(_job in ["momea","nasua"])}) exitWith {false};
if (((AFW_state getOrDefault ["overdue",createHashMap]) getOrDefault ["stage","offered"]) in ["clerk","witness","search","walk","drive","recovery"]) exitWith {false};
if ((AFW_state getOrDefault ["priorities",createHashMap]) getOrDefault ["field",""] != "" || {AFW_state get "active" != ""} || {AFW_state get _job != "offered"} || {count (_campaign get "active") != 0}) exitWith {false};
if (_job == "nasua" && {((_campaign get "districts") get (AFW_campaignWorld # 0 # 0)) get "status" != "operating"}) exitWith {false};
if (_job == "nasua" && {private _watch = (_campaign get "teams") get "Harbour Watch"; _watch # 0 != "" || {_watch # 2 != ""}}) exitWith {false};
if (_job == "nasua") then {
    private _watch = (_campaign get "teams") get "Harbour Watch";
    _watch set [2,AFW_state get "yardId"];
};
AFW_state set ["active",_job];
AFW_state set [_job,["observe","muster"] select (_job == "nasua")];
call AFW_fnc_materialize;
diag_log format ["[AFW] Accepted %1",_job];
true
