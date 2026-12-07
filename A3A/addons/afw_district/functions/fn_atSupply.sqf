params ["_actor"];
if (!alive _actor || {!isNull objectParent _actor}) exitWith {false};
["mapX","flagX","vehicleBox","boxX"] findIf {
    private _desk=missionNamespace getVariable [_x,objNull];
    !isNull _desk && {_actor distance _desk<=7}
}>=0
