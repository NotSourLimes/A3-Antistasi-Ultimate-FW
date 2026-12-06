// Invoked only by the optional local fitting-room shortcut.
if (!hasInterface || {isRemoteExecuted}) exitWith {};
disableSerialization;
waitUntil {uiSleep 0.2; !isNull findDisplay 0};
hostMission [configFile >> "CfgMissions" >> "MPMissions" >> "AFW_Fitting",findDisplay 0];
