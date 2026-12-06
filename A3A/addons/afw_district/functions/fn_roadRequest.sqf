// applyRequest verifies the sender, player and faction. Recheck the physical source for the report.
params ["_action","_actor"];
if (!isServer || {isRemoteExecuted} || {!alive _actor}) exitWith {""};
private _road=AFW_state get "roadDuty";
if (_road getOrDefault ["control",""]!="held") exitWith {"There is no outstanding road detail for this run."};
private _p=AFW_state get "priorities";
private _active=AFW_state get "active";
private _record={
    params ["_line"];
    (_road get "reports") pushBackUnique _line;
    diag_log format ["[AFW] NAS-ROAD-01 | %1 | %2",_action,_line];
    _line
};
if (_action in ["field","observe","defer"]) exitWith {
    if (_actor distance mapX>7 || {!isNull objectParent _actor} || {_active!=""} || {count ((AFW_state get "campaign") get "active")>0} ||
        {_p get "field"!=""} || {((AFW_state get "overdue") get "stage") in ["clerk","witness","search","walk","drive","recovery"]}) exitWith {"Use the HQ contracts board between field jobs."};
    if (_p get "choice"=="") then {["roadBook",_actor] call AFW_fnc_priorityRequest};
    if (_p get "destination"!="yard" || {_p get "yard"!="waiting"} || {_p get "motor"!="queued"}) exitWith {"That trip has already been covered or assigned elsewhere."};
    _road set ["booking",true];
    if (_action=="defer") exitWith {
        if (_road get "plan"=="deferred") exitWith {"Sela is holding the booking."};
        _road set ["plan","deferred"];
        ["Sela Manu: I'll hold the workshop load. Koa and I are available for the district's other call. Come back to the board when you can go."] call _record
    };
    AFW_state set ["active","road"];_road set ["plan",_action];
    [if (_action=="field") then {"Sela Manu: Go to the road turning beside Nasua workshop. Open the approach for LR CL01. You can break off in Local actions."} else {"Sela Manu: Look for the road detail at the Nasua workshop turning. When you see it, use Report the road detail to Sela. I'll keep LR CL01 back."}] call _record
};
if (_action=="leave" && {_active!="road"}) exitWith {""};
if (_action=="leave") exitWith {
    _road set ["plan","deferred"];AFW_state set ["active",""];
    ["PMC: Breaking off. Sela is holding the load and can offer the road again."] call _record
};
if !(_action in ["report","sighting"]) exitWith {""};
private _site=_road get "site";
if (_actor distance2D _site>170 || {isNull _actor || {fog>=0.7}}) exitWith {"Report from within sight of the workshop turning."};
private _witnessed=(values AFW_roadObjects) findIf {alive _x && {_x distance2D _site<60} &&
    {_actor distance _x<([65,170] select (sunOrMoon>0.3))} && {([_actor,"VIEW",_x] checkVisibility [eyePos _actor,aimPos _x])>0.45}};
if (_witnessed<0) exitWith {"Get a clear view of a member of the road detail before calling Sela."};
if (_action=="sighting") exitWith {
    ["road-patrol","PMC eyewitness",_site,"Occupation patrol seen at the workshop turning. Its orders are unknown."] call AFW_fnc_fieldIntel;
    "Sighting sent to the field tablet."
};
if (_active!="road" || {_road get "plan"!="observe"}) exitWith {""};
_road set ["plan","reported"];AFW_state set ["active",""];
[format ["%1 · PMC to Sela: I saw an occupation patrol at the Nasua workshop turning, grid %2. LR CL01 is staying back.",[daytime,"HH:MM"] call BIS_fnc_timeToString,mapGridPosition _site]] call _record
