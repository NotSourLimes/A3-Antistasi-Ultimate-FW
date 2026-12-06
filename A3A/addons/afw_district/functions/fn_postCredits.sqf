// Called inside the same unscheduled server transaction that owns the result.
params ["_id", "_delta", "_reason"];
if (!isServer || {isRemoteExecuted} || {_id == ""} || {!finite _delta}) exitWith { false };

private _ledger = AFW_state get "ledger";
private _balance = (AFW_state get "balance") + _delta;
if (_id in _ledger || {_balance < 0}) exitWith { false };

_ledger set [_id, [_delta, _reason]];
AFW_state set ["balance", _balance];
AFW_state set ["lastTxn", [_id, _delta, _reason, _balance]];
diag_log format ["[AFW] Ledger %1 | %2 | %3 | balance %4.", _id, _delta, _reason, _balance];
true
