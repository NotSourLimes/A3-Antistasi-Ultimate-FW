// Resolve the shared preset on the server. Never save the installed-mod list in a campaign.
private _p = [worldName] call AFW_fnc_terrainProfile;
private _kit = +(_p get "kit");
private _usable = {params ["_root","_name"]; getNumber (configFile >> _root >> _name >> "scope") == 2};
private _set = {
    params ["_index","_root","_name"];
    if ([_root,_name] call _usable) then {_kit set [_index,_name]};
};
[3,"CfgWeapons","Project_BJC_blk_2"] call _set;
[4,"CfgWeapons","JCA_V_CarrierRigKBT_01_combat_olive_F"] call _set;
[5,"CfgWeapons","JCA_H_HelmetHBK_olive_F"] call _set;
[5,"CfgWeapons","LKA_H_IHPS_oli"] call _set;
private _pair = {
    params ["_weapon","_mag"];
    ["CfgWeapons",_weapon] call _usable && {["CfgMagazines",_mag] call _usable} &&
        {toLower _mag in ((compatibleMagazines _weapon) apply {toLower _x})}
};
if (["JCA_arifle_M4A1_black_F","JCA_30Rnd_556x45_PMAG"] call _pair) then {
    _kit set [0,"JCA_arifle_M4A1_black_F"]; _kit set [1,"JCA_30Rnd_556x45_PMAG"];
    private _optic = "JCA_optic_MRO_black";
    _kit set [2,if (["CfgWeapons",_optic] call _usable && {_optic in compatibleItems (_kit # 0)}) then {_optic} else {""}];
};
if (missionNamespace getVariable ["AFW_equipmentId","vanilla"] == "rhsusaf" && {call AFW_fnc_rhsReady}) then {
    private _rhs = _p get "equipmentPacks" get "rhsusaf" get "riflePackage";
    {_kit set [_forEachIndex,_x]} forEach _rhs;
};
private _sidearm = ["hgun_P07_F","16Rnd_9x21_Mag"];
if (["JCA_hgun_P320_black_F","JCA_17Rnd_9x19_P320_Mag"] call _pair) then {_sidearm = ["JCA_hgun_P320_black_F","JCA_17Rnd_9x19_P320_Mag"]};
private _police = "U_B_GEN_Soldier_F";
if (["CfgWeapons","Police_uniform_Officer2"] call _usable) then {_police = "Police_uniform_Officer2"};
private _car = "B_GEN_Offroad_01_gen_F";
if (["CfgVehicles","EM_Police_CrownVic"] call _usable && {getNumber (configFile >> "CfgVehicles" >> "EM_Police_CrownVic" >> "transportSoldier") >= 1}) then {_car = "EM_Police_CrownVic"};
private _face = "G_Bandanna_oli";
private _matches = "getNumber (_x >> 'scope') == 2 && {toLower configName _x find 'jca_' == 0} && {toLower getText (_x >> 'displayName') find 'balaclava' >= 0} && {toLower configName _x find 'black' >= 0}" configClasses (configFile >> "CfgGlasses");
if (_matches isNotEqualTo []) then {_face = configName (_matches # 0)};
private _draft = parseSimpleArray (loadFile "\x\A3A\addons\afw_district\pmcFieldDraft.sqf");
if (count _draft != 10 || {missionNamespace getVariable ["AFW_equipmentId","vanilla"] == "rhsusaf"}) then {_draft = []};
[_kit,_sidearm,_police,_car,_face,_draft]
