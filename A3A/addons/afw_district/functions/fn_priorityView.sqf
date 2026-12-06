// Publish only the manifest, named reports and the public pickup or receiving point.
private _p=AFW_state get "priorities";
if (count _p == 0) exitWith {[]};
private _field=_p get "field";
private _leg=_p get "leg";
private _route=[];
if (_field!="" && {_leg in ["collect","carry"]}) then {
    private _clinic=_field=="clinic";
    private _target=AFW_prioritySites get _field;
    private _label=["Nasua mechanics' refuge","Ouméré roadside clinic"] select _clinic;
    private _verb=["Give the parts case to the receiving clerk at the Nasua refuge.","Give the fuel can to the receiving clerk at the roadside clinic."] select _clinic;
    if (!_clinic && {_leg=="carry"} && {(call AFW_fnc_workshopDesk) # 0}) then {
        _target=((AFW_state get "anchors") get "yard") getPos [15,100];
        _label="Nasua workshop desk";_verb="Hand the spares to Miri at the workshop desk. The refuge clerk also takes them.";
    };
    if (_leg=="collect") then {
        _target=_p getOrDefault ["packagePos",AFW_prioritySites get (["parts","fuel"] select _clinic)];
        _label=["Workshop spares pickup","Ouméré depot bay"] select _clinic;
        _verb=["Collect the parts case at the marked pickup.","Collect the fuel can at the marked pickup."] select _clinic;
    };
    _route=[_target,_target,_label,_verb,false];
};
private _lines=[_p get "dispatchNote"];
{private _line=_p getOrDefault [_x,""]; if (_line!="") then {_lines pushBack _line}} forEach ["/signal","residentNote","inspection","fieldNote","clinicNote"];
private _yard=[ "Workshop bookings waiting for spares.","Workshop bookings open." ] select (_p get "yard"=="received");
private _clinic=["Clinic reserve delivery outstanding.","Clinic reserve fuel received."] select (_p get "clinic"=="received");
if (_p get "clinic"=="used") then {_clinic="Clinic reserve issued. The fuel bay is empty."};
if (_p get "choice"!="") then {_lines pushBack (_yard+" "+_clinic)};
[_p get "choice",_field,_leg,_route,_lines,_p get "yard",_p get "clinic",_p get "motor",_p get "destination",AFW_prioritySites get "clinic"]
