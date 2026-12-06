// The server authorises issue. Only the current unit owner applies the loadout.
params [["_unit", objNull, [objNull]], ["_reason", "", [""]], ["_saved", [], [[]]]];
if (isRemoteExecuted && {remoteExecutedOwner != 2 || {_unit != player}}) exitWith { false };
if (!isRemoteExecuted && {!isServer}) exitWith { false };
if (!alive _unit || {!local _unit}) exitWith { false };
private _issue = missionNamespace getVariable ["AFW_fieldIssue",[]];
if (_issue isEqualTo []) exitWith {false};
_issue params ["_kit","_sidearm","","","_face"];
if (_reason == "field facewear") exitWith {
    if (goggles _unit == _face) then {removeGoggles _unit} else {
        if (goggles _unit == "") then {_unit addGoggles _face} else {systemChat "Store your current glasses first."};
    }; true
};
if (_reason == "field pack") exitWith {
    private _old = getUnitLoadout _unit;
    private _target = [_kit # 6,"B_AssaultPack_rgr"] select (backpack _unit == _kit # 6);
    if !(backpack _unit in ["","WR_Belt_Bison_v1","B_AssaultPack_rgr"]) exitWith {systemChat "Store your assigned pack before changing it.";false};
    if (!isNull (backpackContainer _unit) && {loadAbs (backpackContainer _unit) > getNumber (configFile >> "CfgVehicles" >> _target >> "maximumLoad")}) exitWith {systemChat "Transfer some cargo first. It will not fit.";false};
    private _next = _old call AFW_fnc_cloneSave;
    private _cargo = (_old # 5) param [1,[]];
    _next set [5,[_target,_cargo]]; _unit setUnitLoadout _next;
    if (((getUnitLoadout _unit) # 5) isNotEqualTo (_next # 5)) exitWith {_unit setUnitLoadout _old;systemChat "Pack change cancelled. Your cargo was retained.";false};
    true
};
private _rhsMissing = missionNamespace getVariable ["AFW_equipmentId","vanilla"] == "rhsusaf" && {!(call AFW_fnc_rhsReady)};
if (_reason == "saved loadout" && {!_rhsMissing}) exitWith {
    private _resolved = [_saved,_issue] call AFW_fnc_restoreIssue;
    _unit setUnitLoadout _resolved;
    diag_log format ["[AFW] Personal loadout restored | exact match %1 | primary %2.",getUnitLoadout _unit isEqualTo _resolved,primaryWeapon _unit];
    true
};
_kit params ["_rifle","_mag","_optic","_uniform","_vest","_helmet","_pack","_medical","_radio"];
_sidearm params ["_pistol","_pMag"];
private _rounds = getNumber (configFile >> "CfgMagazines" >> _mag >> "count");
private _pRounds = getNumber (configFile >> "CfgMagazines" >> _pMag >> "count");
private _bag = [_pack,[[_medical,2],[_mag,1,_rounds]]];
if (_reason == "HQ reissue" && {backpack _unit != ""}) then {_bag = (getUnitLoadout _unit) # 5};
private _loadout = [
    [_rifle,"","",_optic,[_mag,_rounds],[],""],[],[_pistol,"","","",[_pMag,_pRounds],[],""],
    [_uniform,[[_medical,2],[_pMag,2,_pRounds]]],[_vest,[[_mag,5,_rounds]]],_bag,_helmet,"",[],
    ["ItemMap","ItemGPS",_radio,"ItemCompass","ItemWatch","NVGoggles"]
];
_unit setUnitLoadout _loadout;
private _ok = primaryWeapon _unit == _rifle && {handgunWeapon _unit == _pistol} &&
    {_mag in primaryWeaponMagazine _unit} && {_pMag in handgunMagazine _unit} &&
    {_radio in assignedItems _unit} && {_medical in items _unit} && {backpack _unit == _bag # 0};
diag_log format ["[AFW] Sponsor kit %1 | verified %2 | equipment %3.",_reason,_ok,getUnitLoadout _unit];
if (_reason == "HQ reissue" && {_unit == player}) then {systemChat "Sponsor kit reissued. Your equipped pack and its contents were retained."};
_ok
