// A provisional supplier entity settles with normal suspension on the surveyed surface.
params ["_truck", "_position", "_heading"];
if (!isServer || {isRemoteExecuted} || {!local _truck}) exitWith {};
_truck lock 2;
_truck allowDamage false;
_truck setVectorDirAndUp [[sin _heading, cos _heading, 0], [0,0,1]];
_truck setPosASL [_position # 0, _position # 1, (getTerrainHeightASL _position) + 0.33];
_truck setVelocity [0,0,0];
AFW_issuedOrders set ["supplierCheckAt", diag_tickTime + 6];
diag_log format ["[AFW] Supplier placement %1 | ATL %2 | ASL %3 | heading %4.", AFW_profile get "transportId",
    getPosATL _truck, getPosASL _truck, _heading];
