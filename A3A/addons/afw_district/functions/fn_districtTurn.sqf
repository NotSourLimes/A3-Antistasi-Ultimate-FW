if (!isServer || {isRemoteExecuted}) exitWith {};

// One district review follows the yard outcome. The existing field groups can each cover one duty.
if (AFW_state get "nasua" != "resolved" || {(AFW_state get "districtTurn") isNotEqualTo []}) exitWith {};
if ((((AFW_state get "campaign") get "teams") get "Lantern Liaison") # 2 in ["LR-SERVICE-01","district-freight"]) exitWith {};
private _remaining = (AFW_state get "districtDelay") - 1;
AFW_state set ["districtDelay", _remaining max 0];
if (_remaining > 0) exitWith {};

private _workshop = (AFW_state get "nasuaReceipt") # 1 == "held";
private _site = ["refuge", "workshop"] select _workshop;
private _sites = AFW_profile get "districtSites";
(_sites get _site) params ["_anchor", "_offset", "_bearing"];
private _base = (AFW_state get "anchors") get _anchor;
private _ids = AFW_profile get "liaisonIds";
private _class = (AFW_specs get (_ids # 0)) # 1;
private _desk = (_base getPos [_offset, _bearing]) findEmptyPosition [0, 12, _class];
if (_desk isEqualTo [] || {surfaceIsWater _desk}) then { _desk = _base };

private _watch = if (["allies"] call AFW_fnc_groupUnits isEqualTo []) then {"unavailable"} else {
    ["refuge escort", "workshop guard"] select _workshop
};
private _post = if (["occupation"] call AFW_fnc_groupUnits isEqualTo []) then {"unavailable"} else {
    ["yard occupation", "post watch"] select _workshop
};
private _cause = [
    "The town declined a coalition yard presence after the site was lost. Lantern Liaison opened a desk at the refuge.",
    "The town invited a coalition desk at the workshop after the defence. Lantern Liaison took the assignment."
] select _workshop;
private _notice = format ["%1 Harbour Watch duty: %2.", _cause, _watch];
AFW_state set ["districtTurn", [_site, _desk, +date, _notice, _watch, _post]];

private _roster = AFW_state get "roster";
{
    private _pos = _desk getPos [_forEachIndex * 2, 90];
    private _entry=_roster getOrDefault [_x,[true,_pos,180,0,1,"",[]]];
    if !(_entry # 0) then {continue};
    private _liaison=AFW_objects getOrDefault [_x,objNull];
    if (!isNull _liaison) then {
        if (!alive _liaison) then {_entry set [0,false]} else {
            unassignVehicle _liaison; moveOut _liaison; _liaison stop false; _liaison doMove _pos;
        };
    } else {_entry set [1,_pos]};
    _roster set [_x,_entry];
} forEach _ids;
call AFW_fnc_materialize;
diag_log format ["[AFW] District review %1 finalized | desk %2 at %3 | Harbour Watch %4 | post %5 | %6",
    AFW_state get "yardId", _site, _desk, _watch, _post, _cause];
