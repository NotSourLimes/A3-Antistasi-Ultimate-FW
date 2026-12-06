// Preserve quantities, custom slots and attachments. Only remap absent AFW-issued classes.
params ["_saved","_issue"];
private _result = _saved call AFW_fnc_cloneSave;
private _kit = _issue # 0;
private _forcedMags = createHashMap;
private _pairs = [
    ["Project_BJC_blk_2","CfgWeapons",_kit # 3],["LBT6094_v1","CfgWeapons",_kit # 4],
    ["LKA_H_IHPS_oli","CfgWeapons",_kit # 5],["WR_Belt_Bison_v1","CfgVehicles","B_Bergen_oli_F"],
    ["JCA_V_CarrierRigKBT_01_combat_olive_F","CfgWeapons",_kit # 4],["JCA_H_HelmetHBK_olive_F","CfgWeapons",_kit # 5],
    ["JCA_optic_MRO_black","CfgWeapons",_kit # 2],["Police_uniform_Officer2","CfgWeapons",_issue # 2]
];
private _replace = {
    params ["_class"]; if (_class in _forcedMags) exitWith {_forcedMags get _class};
    private _i = _pairs findIf {toLower (_x # 0) == toLower _class && {!isClass (configFile >> (_x # 1) >> _class)}};
    if (_i < 0) exitWith {_class}; (_pairs # _i) # 2
};
{
    _x params ["_slot","_original","_mag","_fallback","_newMag"];
    private _weapon = _result # _slot;
    if (_weapon isNotEqualTo [] && {toLower (_weapon # 0) == toLower _original} && {toLower _original != toLower _fallback} && {(!isClass (configFile >> "CfgWeapons" >> _original)) || {!isClass (configFile >> "CfgMagazines" >> _mag)} || {!(toLower _mag in ((compatibleMagazines _original) apply {toLower _x}))}}) then {
        _weapon set [0,_fallback];
        _forcedMags set [_mag,_newMag];
        {private _item = _weapon # _x; if (_item != "" && {!(_item in compatibleItems _fallback)}) then {_weapon set [_x,""]}} forEach [1,2,3,6];
        private _loaded = _weapon # 4;
        if (_loaded isNotEqualTo []) then {_weapon set [4,[_newMag,(_loaded # 1) min getNumber(configFile >> "CfgMagazines" >> _newMag >> "count")]]};
    };
    _pairs pushBack [_mag,"CfgMagazines",_newMag];
} forEach [[0,"JCA_arifle_M4A1_black_F","JCA_30Rnd_556x45_PMAG",_kit # 0,_kit # 1],[2,"JCA_hgun_P320_black_F","JCA_17Rnd_9x19_P320_Mag",_issue # 1 # 0,_issue # 1 # 1]];
{
    private _container = _result # _x;
    if (_container isEqualTo []) then {continue};
    _container set [0,[_container # 0] call _replace];
    {if ((_x # 0) isEqualType "") then {
        private _old = _x # 0; private _new = [_old] call _replace;
        if (_new != _old) then {_x set [0,_new]; if (count _x == 3 && {isClass (configFile >> "CfgMagazines" >> _new)}) then {_x set [2,(_x # 2) min getNumber(configFile >> "CfgMagazines" >> _new >> "count")]}};
    }} forEach (_container # 1);
} forEach [3,4,5];
_result set [6,[_result # 6] call _replace];
if (_result # 7 != "" && {!isClass (configFile >> "CfgGlasses" >> (_result # 7))} && {toLower (_result # 7) find "jca_" == 0}) then {_result set [7,_issue # 4]};
_result
