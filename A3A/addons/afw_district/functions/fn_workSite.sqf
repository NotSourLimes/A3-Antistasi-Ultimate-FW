// The marked drop works without a prop. These static models have no inventory or saved identity.
private _tableClass = "Land_CampingTable_small_F";
private _tableModel = getText (configFile >> "CfgVehicles" >> _tableClass >> "model");
if (_tableModel == "") exitWith {};
private _position = AFW_workPoint findEmptyPosition [0, 2, _tableClass];
if (_position isEqualTo [] || {surfaceIsWater _position} || {isOnRoad _position}) exitWith {};

private _desk = createSimpleObject [_tableModel, ATLToASL _position];
private _tabletModel = getText (configFile >> "CfgVehicles" >> "Land_Tablet_02_F" >> "model");
if (_tabletModel != "" && {!isNull _desk}) then {
    private _top = (boundingBoxReal _desk) # 1 # 2;
    createSimpleObject [_tabletModel, _desk modelToWorldWorld [0, 0, _top + 0.02]];
};
