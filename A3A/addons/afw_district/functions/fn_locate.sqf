params ["_position"];
if (!hasInterface || {isRemoteExecuted} || {_position isEqualTo []}) exitWith {};
openMap [true, false];
mapAnimAdd [0.25, 0.025, _position];
mapAnimCommit;
