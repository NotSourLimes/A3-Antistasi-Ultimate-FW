private _campaign = AFW_state getOrDefault ["campaign",createHashMap];
if (count _campaign == 0) exitWith {};
call AFW_fnc_departureSnapshot;
private _road=AFW_state getOrDefault ["roadDuty",createHashMap];
if (count _road>0) then {[_road,false,AFW_roadObjects,AFW_roadGroups] call AFW_fnc_campaignActors};
private _active = _campaign get "active";
if (count _active > 0) then { [_active,false] call AFW_fnc_campaignActors };
{
    private _vehicle = AFW_campaignObjects getOrDefault [_x,objNull];
    if (!isNull _vehicle) then {
        (_campaign get "assets") set [_x,[getPosATL _vehicle,getDir _vehicle,damage _vehicle,fuel _vehicle,alive _vehicle]];
    };
} forEach (_campaign get "assets");
