params ["_role"];
if (_role == "police") exitWith {
    ["driverId", "investigatorId"] apply { AFW_objects getOrDefault [AFW_profile get _x, objNull] }
        select { alive _x && {lifeState _x != "INCAPACITATED"} }
};
private _group = AFW_groups getOrDefault [_role, grpNull];
if (isNull _group) exitWith { [] };
units _group select { alive _x && {lifeState _x != "INCAPACITATED"} }
