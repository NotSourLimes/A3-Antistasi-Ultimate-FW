if (!hasInterface || {isRemoteExecuted} || {isNil "AFW_board"}) exitWith {};

params [["_mode", "details"]];
private _view = AFW_board # 1;
if (_mode=="desk") exitWith {hint ((_view get "overdue") # 9)};
private _prices = _view get "prices";
_prices params ["_vehiclePrice", "_relayPrice"];
private _balance = _view get "balance";
private _position = _view get "delivery";
private _bay = _view get "supplierBay";
private _state = _view get "transportStatus";
private _location = if (_position isEqualTo []) then {"Grid assigned at delivery"} else {format ["Grid %1", mapGridPosition _position]};
private _receipt = _view get "transportPayment";
private _purchase = if (_receipt == 0) then {""} else {format ["Receipt %1 | paid %2 credits", _view get "transportId", _receipt]};

if (_mode == "confirm") exitWith {
    if (_state!="available") exitWith {hint format ["Offroad status: %1. Check the supplier ledger for your pickup or the outstanding Nasua spares delivery.",_state]};
    if (_balance<_vehiclePrice) exitWith {hint format ["Team balance %1. The offroad costs %2. Your field issue is free. Ask a resident for quad keys or recover the coalition supply cache when available.",_balance,_vehiclePrice]};
    private _quote = if (_bay isEqualTo []) then {"A clear bay near HQ or the La Rochelle fallback is needed."} else {format ["Preferred pickup, grid %1.", mapGridPosition _bay]};
    private _message = format ["Buy one PMC offroad for %1 credits?<br/>Shared funds %2 → %3.<br/>%4<br/>La Rochelle is the fallback if the ground near HQ is unsuitable. If delivery stays blocked, cancel for a full refund. The delivered offroad belongs to the team.",
        _vehiclePrice, _balance, _balance - _vehiclePrice, _quote];
    if (_bay isEqualTo []) exitWith {hint "The supplier cannot find a clear pickup bay. Keep your credits and check again later."};
    if ([parseText _message, "Confirm offroad purchase", "Buy offroad", "Cancel"] call BIS_fnc_guiMessage) then {
        if (isServer && {local player}) then {
            isNil { [player, "transport", "hq", clientOwner] call AFW_fnc_applyRequest };
        } else {
            [player, "transport", "hq"] remoteExecCall ["AFW_fnc_request", 2];
        };
    };
};

private _lines = [
    format ["PMC operating balance %1 | Resistance fund %2",_balance,_view get "resistanceFund"],
    format ["PMC offroad | %1 credits | %2", _vehiclePrice, _state],
    _purchase, _location,
    format ["Station arrival relay | %1 credits | %2", _relayPrice, ["order before the enquiry", "ordered"] select (_view get "relayOrdered")],
    "Sponsor field issue is free. Use the arsenal for stored gear. Ask a resident at their stand for a quad loan. A held workshop has its own offroad.",
    localize "STR_AFW_R06_PICKUP_OPTIONAL",
    "",
    ["","Resistance paid 20 credits for Lantern Liaison clinic transport."] select (_view get "clinicPaid"),
    "PMC ledger"
];
private _road=_view getOrDefault ["roadDuty",[]];
if (_road isNotEqualTo []) then {_lines insert [4,[_road # 3]]};
{
    _x params ["_id", "_amount", "_reason"];
    _lines pushBack format ["%1 %2 | %3", ["", "+"] select (_amount > 0), _amount, _reason];
} forEach (_view get "history");
hint (_lines joinString (toString [10]));
