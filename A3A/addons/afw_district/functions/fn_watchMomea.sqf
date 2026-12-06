params ["_players"];
private _witness = AFW_objects getOrDefault [(AFW_profile get "residentId"), objNull];
if (!alive _witness || {lifeState _witness == "INCAPACITATED"} || {sunOrMoon < 0.2}) exitWith {};

private _arrivals = _players select {isNull objectParent _x && {_x distance2D AFW_workPoint <= 4}};
private _quality = "";
{
    private _bearing = _witness getDir _x;
    private _sight = [_witness, "VIEW", _x] checkVisibility [eyePos _witness, eyePos _x];
    private _observation = [true, _witness distance _x, cos (_bearing - getDir _witness), _sight, fog] call AFW_fnc_witnessEvidence;
    if (_observation != "") then { _quality = _observation };
    if (_quality == "clear") exitWith {};
} forEach _arrivals;

if (_quality != "") then {
    [(AFW_profile get "observationId"), "workOrderDrop", AFW_workPoint, date, _quality] call AFW_fnc_recordObservation;
};
