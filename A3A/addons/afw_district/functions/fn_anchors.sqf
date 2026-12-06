// Resolve initial anchors from the installed terrain once and keep them in the save.
AFW_towns params ["_stationMarker", "_momeaMarker", "_nasuaMarker"];
private _stationTown = markerPos _stationMarker;
private _momeaTown = markerPos _momeaMarker;
private _nasuaTown = markerPos _nasuaMarker;

private _roadNear = {
    params ["_center", "_radius"];
    private _roads = _center nearRoads _radius;
    _roads = _roads select {!surfaceIsWater (getPosATL _x)};
    private _best = objNull;
    private _distance = _radius + 1;
    {
        if (_x distance2D _center < _distance) then {
            _best = _x;
            _distance = _x distance2D _center;
        };
    } forEach _roads;
    if (isNull _best) exitWith { [] };
    getPosATL _best
};

private _stationRoad = [_stationTown, 220] call _roadNear;
private _enquiryRoad = [_momeaTown, 180] call _roadNear;
private _yardRoad = [_nasuaTown, 180] call _roadNear;
if ([] in [_stationRoad, _enquiryRoad, _yardRoad]) exitWith { createHashMap };

// Look on both sides of the road for usable ground near the intended point.
private _groundNear = {
    params ["_center", "_bearing", "_range", "_class"];
    private _point = _center getPos [_range, _bearing];
    private _result = _point findEmptyPosition [0, 32, _class];
    if (_result isEqualTo [] || {surfaceIsWater _result}) then {
        _point = _center getPos [_range, _bearing + 180];
        _result = _point findEmptyPosition [0, 32, _class];
    };
    if (_result isEqualTo [] || {surfaceIsWater _result}) exitWith { [] };
    _result
};

private _roadBearing = _stationRoad getDir _enquiryRoad;
private _parking=[_stationRoad,(AFW_specs get (AFW_profile get "carId")) # 1,true] call AFW_fnc_pickupBay;
if (_parking isEqualTo []) exitWith {createHashMap};
_parking params ["_station","_stationHeading"];
private _witness = [_enquiryRoad, _roadBearing + 90, 15, ((AFW_specs get (AFW_profile get "residentId")) # 1)] call _groundNear;
private _yardBearing = _yardRoad getDir _enquiryRoad;
private _yard = [_yardRoad, _yardBearing + 90, 25, ((AFW_specs get (AFW_profile get "offroadId")) # 1)] call _groundNear;
if ([] in [_station, _witness, _yard]) exitWith { createHashMap };
private _staging = [_yard, _yardBearing + 180, 225, (AFW_profile get "stagingClass")] call _groundNear;
if (_staging isEqualTo []) exitWith { createHashMap };
private _refuge = [_yard, (_yard getDir _staging) + 180, 175, (AFW_profile get "refugeClass")] call _groundNear;
if (_refuge isEqualTo [] || {_refuge distance2D _staging < 280}) exitWith { createHashMap };

createHashMapFromArray [
    ["station", _station], ["stationRoad", _stationRoad], ["stationHeading",_stationHeading], ["momea", _witness],
    ["enquiryRoad", _enquiryRoad], ["yard", _yard], ["staging", _staging], ["refuge", _refuge]
]
