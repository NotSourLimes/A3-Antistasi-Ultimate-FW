// Pre-ledger saves carry their recorded balance and receipts into the new account.
params ["_record"];
if (!isServer || {isRemoteExecuted}) exitWith { false };

private _ledger = _record getOrDefault ["ledger", createHashMap];
if !(_ledger isEqualType createHashMap) exitWith { false };
if !("ledger" in _record) then {
    private _earned = 0;
    {
        private _receipt = _record get _x;
        if (_receipt isNotEqualTo []) then {
            _ledger set [_receipt # 0, [_receipt # 2, _receipt # 1]];
            _earned = _earned + (_receipt # 2);
        };
    } forEach ["momeaReceipt", "nasuaReceipt"];
    private _opening = _record getOrDefault ["balance", 80 + _earned];
    if !(_opening isEqualType 0 && {finite _opening} && {_opening >= 0}) exitWith { _ledger = objNull };
    _ledger set ["opening", [_opening - _earned, ["sponsor opening", "carried balance adjustment"] select ("balance" in _record)]];
};
if !(_ledger isEqualType createHashMap && {"opening" in _ledger}) exitWith { false };

private _balance = 0;
private _valid = true;
{
    if !(_y isEqualTypeParams [0, ""] && {finite (_y # 0)}) exitWith { _valid = false };
    _balance = _balance + (_y # 0);
} forEach _ledger;
if (!_valid || {_balance < 0}) exitWith { false };
private _transportId = AFW_profile get "transportId";
private _hasBooking = ("supplier-transport" in _ledger) && {!("refund-transport" in _ledger)};
if (_hasBooking != (_transportId in (_record get "roster"))) exitWith { false };
private _delivered = _record getOrDefault ["transportDelivered", false];
if !(_delivered isEqualType true && {!_delivered || {_hasBooking}}) exitWith { false };

_record set ["ledger", _ledger];
_record set ["balance", _balance];
_record set ["transportDelivered", _delivered];
true
