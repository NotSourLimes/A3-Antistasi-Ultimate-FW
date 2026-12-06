params ["_actor","_command","_solo"];
if (!isServer || {isRemoteExecuted}) exitWith { "" };
private _route = call AFW_fnc_fieldRoute;
private _reason = "";
if (!_solo) then { _reason = localize "STR_AFW_R06_TRAVEL_MODE" };
if (_reason == "" && {!isNull objectParent _actor}) then { _reason = localize "STR_AFW_R06_TRAVEL_DISMOUNT" };
if (_reason == "" && {_route # 4} && {_actor distance2D (_route # 0) < 240}) then {
    _reason = localize "STR_AFW_R06_TRAVEL_CONTACT";
};
private _return = _command == "hq";
private _target = [_route # 1,getPosATL mapX] select _return;
if (_command == "serviceRoad") then {
    private _phase=(AFW_state get "serviceRun") getOrDefault ["phase",""];
    if (_actor distance2D mapX > 7 || {AFW_state get "active" != ""} || {count ((AFW_state get "campaign") get "active") != 0} || {_phase == ""}) then {
        _reason="The service-road trip leaves from HQ between contracts after the workshop has reported the route.";
    };
    _target=((AFW_state get "anchors") get "enquiryRoad") getPos [65,160];
};
private _priority=AFW_state getOrDefault ["priorities",createHashMap];
if (_priority getOrDefault ["leg",""]=="carry" && {getPlayerUID _actor==_priority getOrDefault ["holder","-"]}) then {
    _reason="Carry the reserve load to the receiving bay before using solo travel.";
};
if (_reason == "" && {_target isEqualTo []}) then { _reason = localize "STR_AFW_R06_TRAVEL_NO_TARGET" };
private _drop = [];
if (_reason == "") then {
    _drop = _target findEmptyPosition [4,26,typeOf _actor];
    if (_drop isEqualTo [] || {surfaceIsWater _drop}) then { _reason = localize "STR_AFW_R06_TRAVEL_BLOCKED" };
};
private _asset = AFW_profile get "transportId";
private _car = AFW_objects getOrDefault [_asset,objNull];
private _from = getPosATL _actor;
if (_reason != "") exitWith {
    ["field",_command,_from,"rejected",_reason] call AFW_fnc_campaignLog;
    _reason
};
_actor setPosATL _drop;
["field",_command,_from,_drop,format ["%1 parked ATL %2",_asset,if (isNull _car) then {[]} else {getPosATL _car}]]
    call AFW_fnc_campaignLog;
if (_command == "serviceRoad") exitWith {"Momea village approach. Check the field tablet for the workshop report. If the truck is still moving, use Local actions to send a sighting."};
if (_return) then { localize "STR_AFW_R06_TRAVEL_HOME" } else { _route # 3 }
