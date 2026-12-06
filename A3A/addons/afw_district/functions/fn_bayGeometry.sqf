// Inspect the offroad footprint and a straight, clear first leg along its heading.
params ["_center", "_bearing", ["_ignore", objNull]];
if (count _center < 2) exitWith { [false, "no position"] };
private _base = getTerrainHeightASL _center;
private _failed = "";
{
    _x params ["_ahead", "_across"];
    private _point = _center vectorAdd [_ahead * sin _bearing + _across * cos _bearing,
        _ahead * cos _bearing - _across * sin _bearing, 0];
    private _height = getTerrainHeightASL _point;
    private _exit = abs _ahead > 3;
    if (surfaceIsWater _point) exitWith { _failed = "water" };
    if ((surfaceNormal _point) # 2 < 0.965 || {abs (_height - _base) > ([0.33, 1.05] select _exit)}) exitWith {
        _failed = ["uneven footprint", "sloped exit"] select _exit;
    };
    private _start = [_point # 0, _point # 1, _height + 0.12];
    private _end = _start vectorAdd [0, 0, 2.03];
    if (lineIntersectsSurfaces [_start, _end, _ignore, objNull, true, 1, "GEOM", "NONE"] isNotEqualTo []) exitWith {
        _failed = ["blocked footprint", "blocked exit"] select _exit;
    };
} forEach [[0,0], [2.55,1.2], [2.55,-1.2], [-2.55,1.2], [-2.55,-1.2],
    [5,0], [5,1.05], [5,-1.05], [9,0], [9,1.05], [9,-1.05], [13,0], [13,1.05], [13,-1.05],
    [18,0], [18,1.05], [18,-1.05], [23,0], [23,1.05], [23,-1.05]];
[_failed == "", _failed]
