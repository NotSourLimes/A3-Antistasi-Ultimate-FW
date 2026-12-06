// Never infer an empty island from the number of spawned units.
private _held = [];
private _owners = missionNamespace getVariable ["sidesX",locationNull];
{
    if ((_owners getVariable [_x,sideUnknown]) == Occupants && {!(_x in AFW_stockExcluded)}) then {_held pushBackUnique _x};
} forEach ((missionNamespace getVariable ["outposts",[]]) + (missionNamespace getVariable ["airportsX",[]]) +
    (missionNamespace getVariable ["milbases",[]]) + (missionNamespace getVariable ["seaports",[]]) +
    (missionNamespace getVariable ["resourcesX",[]]) + (missionNamespace getVariable ["factories",[]]));
// Stock air, support and reinforcement pools have no common AFW person/vehicle manifest.
[count _held,false,"Ultimate air, support and virtual reinforcements have no reconciled departure manifest."]
