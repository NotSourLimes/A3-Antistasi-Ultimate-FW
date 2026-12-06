params ["_vehicle"];
if (!isRemoteExecuted || {remoteExecutedOwner != 2} || {isNull _vehicle} || {!local _vehicle}) exitWith {};
_vehicle setFuel 1;
