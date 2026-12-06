// Local render only. The equipped weapon, attachments and magazine remain in inventory.
params ["_units"];
if (!hasInterface) exitWith {};
private _tracked = uiNamespace getVariable ["AFW_hipModels",[]];
{
    _x params ["_unit","_handgun","_model"];
    if (!(_unit in _units) || {!alive _unit} || {handgunWeapon _unit != _handgun} ||
        {currentWeapon _unit == _handgun} || {vest _unit != "LBT6094_v1"} ||
        {backpack _unit != "WR_Belt_Bison_v1"}) then {deleteVehicle _model};
} forEach _tracked;
_tracked = _tracked select {!isNull (_x # 2)};
{
    private _unit = _x; private _handgun = handgunWeapon _unit;
    if (!alive _unit || {!(_handgun in ["JCA_hgun_P320_black_F","hgun_P07_F"])} || {currentWeapon _unit == _handgun} ||
        {vest _unit != "LBT6094_v1"} || {backpack _unit != "WR_Belt_Bison_v1"} ||
        {_tracked findIf {_x # 0 == _unit} >= 0}) then {continue};
    private _path = getText (configFile >> "CfgWeapons" >> _handgun >> "model");
    if (_path == "") then {continue};
    private _model = createSimpleObject [_path,getPosASL _unit,true];
    if (isNull _model) then {continue};
    // Both handgun models point down local -X. These axes were measured in the
    // animated pelvis frame with the Bison shell in the same pose as the operator.
    _model attachTo [_unit,[0.25684,0.02979,-0.03047],"pelvis",true];
    _model setVectorDirAndUp [[0.83780,0.54588,0.00986],[-0.52223,0.80651,-0.27715]];
    {
        if (toLower _x find "zasleh" >= 0 || {toLower _x find "muzzle_flash" >= 0}) then {_model hideSelection [_x,true]};
    } forEach selectionNames _model;
    _tracked pushBack [_unit,_handgun,_model];
} forEach _units;
uiNamespace setVariable ["AFW_hipModels",_tracked];
