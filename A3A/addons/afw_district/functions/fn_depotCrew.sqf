// The idle lead, HQ offer and accepted contract share the east-depot actor IDs.
params ["_operation","_origin"];
private _roster = _operation get "actors";
private _id = _operation get "id";
private _lead = _id + "-delegate-1";
private _mate = _id + "-delegate-2";
{
    if (_x in _roster) then {continue};
    private _anchor = _origin getPos [3 + _forEachIndex * 2,125 + _forEachIndex * 35];
    private _spot = _anchor findEmptyPosition [0,6,"C_Man_casual_2_F_tanoan"];
    if (_spot isEqualTo [] || {surfaceIsWater _spot}) then {_spot = +_origin};
    _roster set [_x,["C_Man_casual_2_F_tanoan","civil",_spot,180,0,true]];
} forEach [_lead,_mate];
