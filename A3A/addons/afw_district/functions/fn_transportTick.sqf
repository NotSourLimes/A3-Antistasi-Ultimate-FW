if (!isServer || {isRemoteExecuted}) exitWith {};

private _id = AFW_profile get "transportId";
private _roster = AFW_state get "roster";
if !(_id in _roster) exitWith {};
if (!(_id in AFW_objects) && {(_roster get _id) # 0} &&
    {diag_tickTime >= (AFW_issuedOrders getOrDefault ["supplyRetryAt", 0])}) then {
    AFW_issuedOrders set ["supplyRetryAt", diag_tickTime + 10];
    call AFW_fnc_materialize;
};
private _truck = AFW_objects getOrDefault [_id, objNull];
if !(AFW_state get "transportDelivered") exitWith {
    if (!(_id in AFW_objects) || {diag_tickTime < (AFW_issuedOrders getOrDefault ["supplierCheckAt", 0])}) exitWith {};
    private _surface = if (alive _truck) then {[getPosATL _truck, getDir _truck, _truck] call AFW_fnc_bayGeometry}
        else {[false, "vehicle lost"]};
    if (!alive _truck || {!canMove _truck} || {fuel _truck <= 0} || {!isTouchingGround _truck} ||
        {abs speed _truck > 2} || {!(_surface # 0)}) exitWith {
        diag_log format ["[AFW] Supplier readiness rejected | contact %1 | engine %2 | surface %3.",
            isTouchingGround _truck, canMove _truck, _surface];
        diag_log format ["[AFW] Supplier %1 remains pending | failed drop at %2 | damage %3 | can move %4 | fuel %5.",
            _id, getPosATL _truck, damage _truck, canMove _truck, fuel _truck];
        if (alive _truck && {AFW_state get "supplierRecovering"}) exitWith {
            AFW_issuedOrders set ["supplierCheckAt", diag_tickTime + 10];
            private _attempt = (AFW_issuedOrders getOrDefault ["supplierBayAttempt", 0]) + 1;
            AFW_issuedOrders set ["supplierBayAttempt", _attempt];
            private _origin = if (isNil "mapX") then {[]} else {getPosATL mapX};
            private _next = [_origin, typeOf _truck, true, _attempt, _truck] call AFW_fnc_pickupBay;
            if (_next isNotEqualTo []) then {
                _next params ["_position", "_heading"];
                _roster set [_id, [true, _position, _heading, 0, 1, "", []]];
                AFW_state set ["supplierBay", _position];
                _truck setDamage 0;
                [_truck, _position, _heading] call AFW_fnc_placeSupply;
            };
        };
        if (!isNull _truck) then { deleteVehicle _truck };
        AFW_objects deleteAt _id;
        AFW_issuedOrders set ["supplyRetryAt", diag_tickTime + 10];
        AFW_issuedOrders set ["supplierBayAttempt", (AFW_issuedOrders getOrDefault ["supplierBayAttempt", 0]) + 1];
    };
    private _pos = getPosATL _truck;
    _truck allowDamage true;
    _truck lock 0;
    AFW_state set ["transportDelivered", true];
    AFW_state set ["supplierRecovering", false];
    AFW_state set ["supplierBay", _pos];
    (_roster get _id) set [1, _pos];
    diag_log format ["[AFW] Supplier delivered %1 at %2 | plate %3.", _id, _pos, getPlateNumber _truck];
};
private _bay = AFW_state get "supplierBay";
if (alive _truck && {_bay isNotEqualTo []} &&
    {AFW_issuedOrders getOrDefault ["markedSupplierBay",[]] isNotEqualTo _bay}) then {
    private _old = missionNamespace getVariable ["AFW_pickupCone",objNull];
    if (!isNull _old) then { deleteVehicle _old };
    private _nominal = _bay getPos [7,((_roster get _id) # 2) + 90];
    private _spot = _nominal findEmptyPosition [0,4,"Land_RoadCone_F"];
    if (_spot isNotEqualTo [] && {!surfaceIsWater _spot} && {_spot distance2D _bay >= 5}) then {
        AFW_pickupCone = createSimpleObject ["Land_RoadCone_F",ATLToASL _spot];
    };
    AFW_issuedOrders set ["markedSupplierBay",+_bay];
};
if (alive _truck && {!(AFW_state get "transportCollected")} &&
    {isPlayer driver _truck || {_bay isNotEqualTo [] && {_truck distance2D _bay > 18}}}) then {
    AFW_state set ["transportCollected", true];
    diag_log format ["[AFW] Supplier collection %1 | grid %2 | player driver %3.", _id, mapGridPosition _truck, isPlayer driver _truck];
};
