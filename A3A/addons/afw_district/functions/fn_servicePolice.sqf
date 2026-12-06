params ["_run","_players"];
private _case = "MOM-ROAD-01";
private _incident = _run getOrDefault ["incident",""];
private _truck = AFW_serviceObjects getOrDefault ["vehicle",objNull];
if (_incident == "" && {!isNull _truck} && {!(_run getOrDefault ["shopWithdrawn",false])}) then {
    private _toma = AFW_objects getOrDefault [(AFW_profile get "streetIds") # 1,objNull];
    private _radius = [75,25] select (sunOrMoon < 0.3);
    if (alive _toma && {_toma distance2D _truck < _radius} && {([_toma,"VIEW",_truck] checkVisibility [eyePos _toma,aimPos _truck]) > 0.35} && {fog < 0.65}) then {
        _incident="reported";
        _run set ["incident",_incident];
        _run set ["witness",format ["Toma Ratu, %1:%2: I saw the occupation truck pass the Momea shop. I could not see what it carried.",date # 3,date # 4]];
        _run set ["caseAge",0];
    };
};
if !(_incident in ["reported","assigned","responding"]) exitWith {};
private _age=(_run getOrDefault ["caseAge",0])+1;
_run set ["caseAge",_age];
private _duty=AFW_state get "duty";
if (_incident == "reported") exitWith {
    if (_duty == "station" && {AFW_state get "active" != "momea"}) then {
        AFW_state set ["dutyCase",_case]; AFW_state set ["dutyMotion",[[],0]]; AFW_state set ["duty","outbound"];
        _run set ["incident","assigned"]; _run set ["caseAge",0];
        ["dispatched","Station checking Toma's road sighting. No suspect identified."] call AFW_fnc_logDuty;
    } else {if (_age >= 65) then {_run set ["incident","unavailable"]; _run set ["witness",(_run get "witness")+" The station had no free crew during the call."]}};
};
if (AFW_state get "dutyCase" != _case || {_duty == "unavailable"}) exitWith {_run set ["incident","unavailable"]};
if (_duty != "attending") exitWith {
    if (_age >= 260) then {
        _run set ["incident","unreached"];
        _run set ["caseNote","La Rochelle station desk: The duty car could not reach the road in time. The sighting remains unconfirmed."];
        AFW_state set ["duty","returning"]; AFW_state set ["dutyMotion",[[],0]];
        ["recalled","The duty car did not reach the road. The reported sighting remains unconfirmed."] call AFW_fnc_logDuty;
    };
};
private _onScene=(_run getOrDefault ["onScene",0])+1;
_run set ["onScene",_onScene];
private _officer=AFW_objects getOrDefault [AFW_profile get "investigatorId",objNull];
private _attacker=missionNamespace getVariable ["AFW_roadAttacker",objNull];
if (_incident == "assigned" && {alive _officer} && {alive _attacker} && {_attacker distance _officer < 65} &&
    {([_officer,"VIEW",_attacker] checkVisibility [eyePos _officer,aimPos _attacker]) > 0.3}) then {
    private _responders=createGroup [resistance,true];
    { if (alive _x && {local _x}) then { unassignVehicle _x; moveOut _x; [_x] joinSilent _responders; _x enableAI "PATH"; _x enableAI "AUTOCOMBAT"; _x setCaptive false; _x doTarget _attacker; _x doFire _attacker } }
        forEach (["police"] call AFW_fnc_groupUnits);
    AFW_groups set ["police",_responders];
    _responders setBehaviourStrong "COMBAT"; _responders setCombatMode "RED";
    _run set ["incident","responding"]; _run set ["caseAge",0];
    ["assistance","Officer under fire. The duty driver is the only local backup."] call AFW_fnc_logDuty;
} else {
    if (_onScene >= 55) then {
        private _crew=["police"] call AFW_fnc_groupUnits;
        private _home=AFW_groups getOrDefault ["police",grpNull];
        if (isNull _home || {side _home != civilian}) then {_home=createGroup [civilian,true]; AFW_groups set ["police",_home]};
        {[_x] joinSilent _home; _x setCaptive true; _x disableAI "AUTOCOMBAT"} forEach _crew;
        _home setBehaviourStrong "CARELESS"; _home setCombatMode "BLUE";
        _run set ["incident","closed"]; AFW_state set ["duty","returning"]; AFW_state set ["dutyMotion",[[],0]];
        ["cleared","The station closed the road enquiry and recalled its surviving crew."] call AFW_fnc_logDuty;
    };
};
