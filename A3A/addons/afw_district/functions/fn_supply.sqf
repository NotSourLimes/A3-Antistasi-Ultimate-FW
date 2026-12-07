// The caller validates the player and interaction range before entering this transaction.
params ["_operation"];
if (!isServer || {isRemoteExecuted}) exitWith { "" };

private _ledger = AFW_state get "ledger";
private _transportId = AFW_profile get "transportId";
private _roster = AFW_state get "roster";
(AFw_profile get "prices") params ["_vehiclePrice", "_relayPrice"];
switch (_operation) do {
    case "contribute": {
        private _id="north-clinic-contribution";
        if (_id in _ledger) exitWith {"This district contribution has already been received."};
        if !([_id,-30,"PMC contribution to resistance transport"] call AFW_fnc_postCredits) exitWith {"The PMC needs 30 credits for this contribution."};
        private _fund=(AFW_state get "resistanceFund")+30;
        AFW_state set ["resistanceFund",_fund];
        (AFW_state get "resistanceLedger") set [_id,[30,"Received from PMC"]];
        format ["Receipt: PMC paid 30 to the resistance. PMC %1, resistance %2.",AFW_state get "balance",_fund]
    };
    case "relay": {
        if ("supplier-relay" in _ledger) exitWith { "The arrival relay is already active for this campaign." };

        if !(["supplier-relay", -_relayPrice, "Station arrival relay"] call AFW_fnc_postCredits) exitWith { format ["The station arrival relay costs %1 credits.", _relayPrice] };
        "District dispatch receiver active. Watch the field tablet for partial station calls and confirmed Momea arrivals."
    };
    case "transport": {
        if ("supplier-transport" in _ledger) exitWith { "The single PMC offroad purchase has already been used." };
        private _dispatch=AFW_state getOrDefault ["priorities",createHashMap];
        if (_dispatch getOrDefault ["choice",""]!="" && {_dispatch get "yard"!="received"}) exitWith {"Nasua dispatcher: Offroad bookings are on hold until the workshop receives its spares. Your credits are untouched."};
        if ((AFW_state get "balance") < _vehiclePrice) exitWith { format ["The PMC offroad costs %1 credits.", _vehiclePrice] };
        private _class = (AFW_specs get _transportId) # 1;
        private _hq = getPosATL mapX;
        private _bay = [_hq, _class, true] call AFW_fnc_pickupBay;
        if (_bay isEqualTo []) exitWith { "No suitable pickup bay is clear. Your balance stays the same." };
        _bay params ["_position", "_heading"];
        if !(["supplier-transport", -_vehiclePrice, "PMC offroad purchase"] call AFW_fnc_postCredits) exitWith { "" };
        _roster set [_transportId, [true, _position, _heading, 0, 1, "", []]];
        AFW_state set ["supplierBay", _position];
        diag_log format ["[AFW] Supplier reserved %1 | preferred grid %2 | awaiting delivery.", _transportId, mapGridPosition _position];
        format ["%1 receipt | paid %2 | %3 PMC credits left. Preferred pickup grid %4. Use Locate supplier offroad for the delivered position. You can cancel while delivery is pending.",
            _transportId, _vehiclePrice, AFW_state get "balance",mapGridPosition _position]
    };
    case "recoverTransport": {
        if !(call AFW_fnc_supplyFault) exitWith { "Recovery is for an unoccupied vehicle still stranded at its delivery bay." };
        private _truck = AFW_objects get _transportId;
        private _bay = [getPosATL mapX, typeOf _truck, true, 0, _truck] call AFW_fnc_pickupBay;
        if (_bay isEqualTo []) exitWith { "No suitable bay is clear. The paid offroad remains at its recorded location." };
        _bay params ["_position", "_heading"];
        _roster set [_transportId, [true, _position, _heading, 0, 1, "", []]];
        AFW_state set ["supplierBay", _position];
        AFW_state set ["transportDelivered", false];
        AFW_state set ["transportCollected", false];
        AFW_state set ["supplierRecovering", true];
        _truck setDamage 0;
        _truck setFuel 1;
        [_truck, _position, _heading] call AFW_fnc_placeSupply;
        diag_log format ["[AFW] Recovery kept the original vehicle and debit for %1.", _transportId];
        "The supplier is recovering the same offroad at the marked bay. Your balance stays the same.";
    };
    case "cancelTransport": {
        if (!(_transportId in _roster) || {AFW_state get "transportDelivered"} || {AFW_state get "supplierRecovering"}) exitWith { "Only an undelivered offroad purchase can be cancelled." };
        if !(["refund-transport", -((_ledger get "supplier-transport") # 0), "Cancelled undelivered PMC offroad"] call AFW_fnc_postCredits) exitWith { "" };
        private _candidate = AFW_objects getOrDefault [_transportId, objNull];
        if (!isNull _candidate) then { deleteVehicle _candidate };
        AFW_objects deleteAt _transportId;
        _roster deleteAt _transportId;
        "Undelivered purchase cancelled and refunded. The supplier has closed this quote."
    };
    case "recovery": {
        if ("recovery-cache" in _ledger || {(AFW_state get "active") != ""} || {AFW_state get "balance" >= _vehiclePrice}) exitWith {
            "The emergency recovery job is for teams below the offroad price with no active contract."
        };
        if (["recovery-cache", 30, "Coalition supply cache recovered"] call AFW_fnc_postCredits) then {
            "Supply cache recovered. The coalition paid 30 credits. Check the HQ board."
        } else { "" }
    };
    default { "" };
}
