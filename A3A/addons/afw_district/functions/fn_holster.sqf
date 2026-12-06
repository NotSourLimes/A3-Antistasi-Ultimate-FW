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
    if (!alive _unit || {_handgun == ""} || {currentWeapon _unit == _handgun} ||
        {vest _unit != "LBT6094_v1"} || {backpack _unit != "WR_Belt_Bison_v1"} ||
        {_tracked findIf {_x # 0 == _unit} >= 0}) then {continue};
    private _path = getText (configFile >> "CfgWeapons" >> _handgun >> "model");
    if (_path == "") then {continue};
    private _model = createSimpleObject [_path,getPosASL _unit,true];
    if (isNull _model) then {continue};
    _model attachTo [_unit,[0.18,-0.075,-0.01],"pelvis",false];
    _model setVectorDirAndUp [[0,-0.30,-0.954],[0,0.954,-0.30]];
    _tracked pushBack [_unit,_handgun,_model];
} forEach _units;
uiNamespace setVariable ["AFW_hipModels",_tracked];
