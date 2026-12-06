// A player-parked car belongs where it was left. Recover only an issued vehicle still near its delivery bay.
if (!isServer || {isRemoteExecuted}) exitWith { false };
private _id = AFW_profile get "transportId";
private _truck = AFW_objects getOrDefault [_id, objNull];
private _issued = AFW_state get "supplierBay";
if (!alive _truck || {!local _truck} || {crew _truck findIf {alive _x} >= 0} ||
    {!(AFW_state get "transportDelivered")} || {AFW_state get "transportCollected"} || {_issued isEqualTo []} || {_truck distance2D _issued > 9}) exitWith { false };
private _surface = [getPosATL _truck, getDir _truck, _truck] call AFW_fnc_bayGeometry;
!(_surface # 0) || {!isTouchingGround _truck} || {!canMove _truck}
