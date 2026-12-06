// One named result records the consequence before the regional review samples it.
params ["_districtId","_townId","_operation","_family","_delta","_reason",["_pay",0]];
private _campaign = AFW_state get "campaign";
private _applied = _campaign get "applied";
if (_operation in _applied) exitWith {
    [_districtId,_operation,"settled","settled","duplicate result ignored"] call AFW_fnc_campaignLog;
    false
};
private _town = (((_campaign get "districts") get _districtId) get "towns") getOrDefault [_townId,createHashMap];
if (count _town > 0) then {
    private _stance = _town get "stance";
    { _stance set [_forEachIndex, ((_x + (_delta # _forEachIndex)) max -2) min 2] } forEach +_stance;
    if (_family != "" && {_delta select {_x > 0} isNotEqualTo []} && {(_delta select {_x < 0}) isEqualTo []}) then {
        (_town get "endorsed") pushBackUnique _family;
    };
    _town set ["reason",_reason];
};
private _next = (_campaign get "review") + 1;
_applied set [_operation, _next];
if (_pay > 0) then { [_operation,_pay,_reason] call AFW_fnc_postCredits };
[_districtId,_operation,"open","settled",_reason] call AFW_fnc_campaignLog;
[_operation,_reason] call AFW_fnc_campaignReview;
true
