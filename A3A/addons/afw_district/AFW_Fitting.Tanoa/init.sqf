if (!hasInterface || {!isServer} || {!isMultiplayer}) exitWith {};
waitUntil {uiSleep 0.1; !isNull player && {local player}};
enableSaving [false,false];
player allowDamage false;
setDate [2035,6,12,12,30];
AFW_fieldIssue = call AFW_fnc_fieldIssue;
[player,"fitting room"] call AFW_fnc_issueKit;
AFW_fittingIssue = getUnitLoadout player;
AFW_fittingCrate = "Box_NATO_Equip_F" createVehicleLocal (player modelToWorld [0,2,0]);
AFW_fittingCrate setPosATL (player getPos [1.8,getDir player]);
clearItemCargo AFW_fittingCrate;
clearWeaponCargo AFW_fittingCrate;
clearMagazineCargo AFW_fittingCrate;
clearBackpackCargo AFW_fittingCrate;
AFW_fittingCrate addEventHandler ["ContainerOpened",{true}];
private _person = player;
["restore"] call AFW_fnc_fittingDraft;
{
    _x params ["_label","_command","_priority"];
    AFW_fittingCrate addAction [_label,{params ["","","","_command"];[_command] call AFW_fnc_fittingDraft},_command,_priority,true,true,"","_this == player",4];
} forEach [["Build PMC loadout","open",8],["Save PMC loadout","save",7],["Restore saved PMC loadout","restore",5],["Inspect right hip","inspect",6]];
player switchCamera "EXTERNAL";
hint "HQ supply crate: Build PMC loadout opens the full arsenal. Close it to inspect the outfit, then choose Save PMC loadout at the crate.";
diag_log text format ["[AFW FIT] Ready MP %1 server %2 interface %3 owner %4 · SSPCM patches %5",isMultiplayer,isServer,hasInterface,clientOwner,("toLower configName _x find 'sspcm' >= 0" configClasses (configFile >> "CfgPatches")) apply {configName _x}];
while {alive _person} do {
    [[_person]] call AFW_fnc_holster;
    uiSleep 0.15;
};
[[]] call AFW_fnc_holster;
