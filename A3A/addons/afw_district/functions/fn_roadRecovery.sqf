// Only the northern service duty owns these orders. No ambient vehicle is touched.
params ["_run","_truck","_goal"];
private _driver = driver _truck;
if (!canMove _truck || {!alive _driver} || {!local _driver} || {isPlayer _driver} || {lifeState _driver == "INCAPACITATED"} ||
    {_truck distance2D _goal < 35} || {!((_run get "phase") in ["delivery","patrol"])}) exitWith {};
private _pos = getPosATL _truck;
private _sample = _run getOrDefault ["roadSample",[]];
if (_sample isEqualTo [] || {_sample # 0 isNotEqualTo _goal}) then {
    _sample = [+_goal,+_pos,0,0,[]]; _run set ["roadSample",_sample];
};
private _via = _sample # 4;
if (_via isNotEqualTo [] && {_truck distance2D _via < 12}) then {
    (group _driver) move _goal; _sample set [4,[]];
};
if (_pos distance2D (_sample # 1) >= 5) exitWith {
    _sample set [1,+_pos]; _sample set [2,0]; _sample set [3,0];
    _run set ["roadBlocked",false];
};
if (abs speed _truck > 2) exitWith {};
_sample set [2,(_sample # 2)+1];
if ((_sample # 2) < 18 || {_sample # 3 >= 2}) exitWith {};
_sample set [2,0]; _sample set [3,(_sample # 3)+1];
private _roads = _pos nearRoads 30;
private _candidates = [];
if (_roads isNotEqualTo []) then {
    {private _point = getPosATL _x;
        if (_point distance2D _pos > 12 && {nearestObjects [_point,["LandVehicle","Static"],4] isEqualTo []}) then {
            _candidates pushBack [_point distance2D _goal,_forEachIndex,_point];
        };
    } forEach roadsConnectedTo (_roads # 0);
};
_candidates sort true;
private _target = if (_candidates isEqualTo []) then {_goal} else {_candidates # 0 # 2};
_sample set [4,if (_target isEqualTo _goal) then {[]} else {_target}];
(group _driver) move _target;
_run set ["roadBlocked",true];
["north","LR-SERVICE-01","road obstruction","retry",[_sample # 3,_pos,_target,_goal,round speed _truck]] call AFW_fnc_campaignLog;
