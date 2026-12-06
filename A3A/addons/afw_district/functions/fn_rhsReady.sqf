private _packs=([worldName] call AFW_fnc_terrainProfile) getOrDefault ["equipmentPacks",createHashMap];
private _pack=_packs getOrDefault ["rhsusaf",createHashMap];
if ((_pack getOrDefault ["patches",[]]) findIf {!isClass (configFile >> "CfgPatches" >> _x)} >= 0) exitWith {false};
private _classes=_pack getOrDefault ["riflePackage",[]];
if (count _classes != 3) exitWith {false};
_classes params ["_rifle","_mag","_optic"];
isClass (configFile >> "CfgWeapons" >> _rifle) && {isClass (configFile >> "CfgWeapons" >> _optic)} &&
    {(compatibleMagazines _rifle) findIf {toLower _x == toLower _mag} >= 0} &&
    {(compatibleItems _rifle) findIf {toLower _x == toLower _optic} >= 0}
