// Return [ground ATL, heading]. The surveyed fallback is part of the terrain profile.
params ["_origin", "_class", "_findClear", ["_attempt", 0], ["_ignore", objNull]];
private _candidates = [];
if (_origin isNotEqualTo []) then {
    // Prefer a connected road so the first leg leads into the local road network.
    private _roads = [];
    { _roads pushBack [_origin distance2D _x, _forEachIndex, _x] } forEach (_origin nearRoads 65);
    _roads sort true;
    {
        private _road = _x # 2;
        {
            _candidates pushBack [getPosATL _road, _road getDir _x, true];
        } forEach roadsConnectedTo _road;
    } forEach (_roads select [0, 12]);
};
{
    _candidates pushBack (_x + [true]);
} forEach (AFW_profile getOrDefault ["supplierFallback", []]);
if (_origin isNotEqualTo []) then {
    private _angles = [0, 45, 90, 135, 180, 225, 270, 315];
    private _radius = [22, 32, 42, 52] select (_attempt mod 4);
    {
        private _angle = (_x + 45 * _attempt) mod 360;
        _candidates pushBack [_origin getPos [_radius, _angle], _angle];
    } forEach _angles;
};

private _bay = [];
{
    _x params ["_nominal", "_heading", ["_roadBay", false]];
    private _position = _nominal;
    if (_findClear) then {
        _position = _nominal findEmptyPosition [0, 5, _class];
        if (_position isNotEqualTo [] && {((nearestObjects [_position, ["LandVehicle"], 6]) - [_ignore]) isNotEqualTo []}) then {
            _position = [];
        };
    };
    if (_position isEqualTo [] || {_roadBay && {_nominal distance2D _position > 2}}) then { continue };
    private _result = [_position, _heading, _ignore] call AFW_fnc_bayGeometry;
    if !(_result # 0) then { continue };
    _position set [2, 0];
    if (_bay isEqualTo []) exitWith { _bay = [_position, _heading] };
} forEach _candidates;
_bay
