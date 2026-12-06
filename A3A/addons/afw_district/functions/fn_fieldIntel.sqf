// One durable observation per source/event. Only these cards are replicated.
params ["_key","_source","_position","_account",["_observed",date]];
if (!isServer || {isRemoteExecuted}) exitWith {};
private _reports=AFW_state get "fieldReports";
if (_key in _reports) exitWith {};
_reports set [_key,[_source,+_observed,mapGridPosition _position,_account,[],+date,AFW_state getOrDefault ["fieldClock",0]]];
diag_log format ["[AFW] Field report %1 | %2 | %3",_key,_source,_account];
