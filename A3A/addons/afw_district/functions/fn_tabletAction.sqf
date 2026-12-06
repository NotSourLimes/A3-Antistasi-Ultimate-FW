params ["_key"];
if (!hasInterface || {isNil "AFW_board"}) exitWith {};
private _route = (AFW_board # 1) get "fieldRoute";
if (_key in ["mapHQ","mapJob"]) exitWith {
    private _target = [_route # 0,getPosATL mapX] select (_key == "mapHQ");
    if (_key == "mapJob" && {_target isEqualTo []}) then {_target = ((AFW_board # 1) getOrDefault ["depotAfter",[]]) param [3,[]]};
    if (_target isEqualTo []) exitWith { systemChat (localize "STR_AFW_R06_TRAVEL_NO_TARGET") };
    closeDialog 0;
    [_target] call AFW_fnc_locate;
};
closeDialog 0;
if (isServer && {local player}) then {
    isNil { [player,_key,"fieldRoute",clientOwner] call AFW_fnc_applyRequest };
} else {
    [player,_key,"fieldRoute"] remoteExecCall ["AFW_fnc_request",2];
};
