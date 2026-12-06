// The server authorises issue. Only the current unit owner applies the loadout.
params [["_unit", objNull, [objNull]], ["_reason", "", [""]], ["_saved", [], [[]]]];
if (isRemoteExecuted && {remoteExecutedOwner != 2 || {_unit != player}}) exitWith { false };
if (!isRemoteExecuted && {!isServer}) exitWith { false };
if (!alive _unit || {!local _unit}) exitWith { false };
private _profile = [worldName] call AFW_fnc_terrainProfile;
private _rhs = _profile get "equipmentPacks" get "rhsusaf" get "riflePackage";
private _rhsReady = call AFW_fnc_rhsReady;
private _fallback = missionNamespace getVariable ["AFW_equipmentId","vanilla"] == "rhsusaf" && {!_rhsReady};
if (_fallback && {_unit == player}) then {systemChat "RHSUSAF kit unavailable. Sponsor issued vanilla equipment. Your stored loadout is reserved for the next RHSUSAF session."};
if (_reason == "saved loadout" && {!_fallback}) exitWith {
    _unit setUnitLoadout _saved;
    private _actual = getUnitLoadout _unit;
    diag_log format ["[AFW] Personal loadout restored | exact match %1 | primary %2.",
        _actual isEqualTo _saved, primaryWeapon _unit];
    _actual isEqualTo _saved
};

private _kit = _profile getOrDefault ["kit", []];
if (_kit isEqualTo []) exitWith { false };
_kit params ["_rifle", "_mag", "_optic", "_uniform", "_vest", "_helmet", "_pack", "_medical", "_radio"];
if (!_fallback && {missionNamespace getVariable ["AFW_equipmentId","vanilla"] == "rhsusaf"}) then { _rifle=_rhs # 0; _mag=_rhs # 1; _optic=_rhs # 2 };
private _rounds = getNumber (configFile >> "CfgMagazines" >> _mag >> "count");
if (_rounds <= 0 || {(compatibleMagazines _rifle findIf {toLower _x == toLower _mag}) < 0}) exitWith {
    diag_log format ["[AFW] Sponsor kit has no compatible magazine for %1.", _rifle];
    false
};

_unit setUnitLoadout [
    [_rifle, "", "", _optic, [_mag, _rounds], [], ""], [], [],
    [_uniform, [[_medical, 2]]],
    [_vest, [[_mag, 5, _rounds]]],
    [_pack, [[_medical, 2], [_mag,1,_rounds]]],
    _helmet, "", [], ["ItemMap", "ItemGPS", _radio, "ItemCompass", "ItemWatch", "NVGoggles"]
];

private _actual = getUnitLoadout _unit;
private _ok = (_actual # 0 # 0) == _rifle && {toLower (_actual # 0 # 3) == toLower _optic} &&
    {toLower (_actual # 0 # 4 # 0) == toLower _mag && {(_actual # 0 # 4 # 1) == _rounds}} &&
    {{toLower (_x # 0) == toLower _mag && {!(_x # 2)} && {_x # 1 == _rounds}} count magazinesAmmoFull _unit == 6} && {{_x == _medical} count items _unit == 4} &&
    {uniform _unit == _uniform} && {vest _unit == _vest} && {headgear _unit == _helmet} &&
    {backpack _unit == _pack} && {_radio in assignedItems _unit};
diag_log format ["[AFW] Sponsor kit %1 | unitside %2 | verified %3 | equipment %4.",
    _reason, side group _unit, _ok, _actual];
if (_unit == player && {_reason == "HQ reissue"}) then { systemChat "Sponsor kit reissued." };
_ok
