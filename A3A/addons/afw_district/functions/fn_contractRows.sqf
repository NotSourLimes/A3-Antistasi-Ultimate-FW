// The board and its current assignment use only the published campaign view.
params ["_board","_atHQ"];
private _rows=[];
private _dispatch=_board getOrDefault ["priorities",[]];
private _field=_dispatch param [1,""];
private _route=_board get "fieldRoute";
private _busy=_board get "active" != "" || {_board get "campaignBusy"} || {_field!=""};
if (_busy) then {
    private _cue=_board getOrDefault ["workCue",[]];
    private _instruction=if (_cue isEqualTo []) then {_route # 3} else {_cue # 1};
    private _title=switch (_field) do {case "clinic":{"Ouméré clinic fuel"};case "yard":{"Nasua workshop"};default {_route # 2}};
    _rows pushBack ["Current assignment · "+_title,(_route # 2)+" · "+_instruction,"track","tablet","Track job"];
};
if (!_atHQ || {_dispatch isEqualTo []}) exitWith {_rows};
_dispatch params ["_choice","","","","","_yard","_clinic","_motor","_destination"];
if (_choice!="") exitWith {
    if (!_busy) then {
        {
            _x params ["_site","_status","_title","_effect","_code"];
            if (_status=="waiting" && {_site!=_destination || {!(_motor in ["queued","travelling"])}}) then {
                _rows pushBack [_title,_effect,_code,"priorities","Take reserve"];
            };
        } forEach [["yard",_yard,"Recover Nasua workshop spares","Take the reserve case to the mechanics' refuge to release offroad bookings.","reliefYard"],
            ["clinic",_clinic,"Recover the Ouméré fuel load","Deliver the reserve can to the clinic clerk to stock one vehicle refill.","reliefClinic"]];
    };
    _rows
};
private _available=_board get "dispatchVanFree";
private _pump=_board get "pumpOperating";
private _advice=if (_pump) then {"Sela recommends sending Lantern to the clinic. The reopened pump needs its next fuel load."}
    else {"Sela recommends sending Lantern to Nasua. The workshop needs spares to release offroad bookings."};
private _availability=if (_available) then {"Sela has one van. Your team can cover the other call."} else {"Sela and Koa have another duty. Their delivery must wait until they are free."};
if (!_busy && {_clinic=="waiting" && {_yard=="waiting"}}) then {
    private _armed=_board get "nasua"=="offered" && {_board get "northOperating"};
    private _yardTask=if (_armed) then {"Defend Nasua's repair crew"} else {"Deliver workshop spares to Nasua"};
    private _yardWork=if (_armed) then {"Hold the yard for Ana's crew, or bring the survivors out."} else {"Take the parts case to the mechanics' refuge."};
    private _yardRow=[_yardTask+" · Lantern takes fuel",_yardWork+" The workshop waits for your crew. Lantern's delivery can stock one clinic refill.","yard","priorities",["Take delivery","Take defence"] select _armed];
    private _booking=if (_board getOrDefault ["transportPayment",0]>0) then {"Your team already booked its offroad."} else {"Nasua bookings wait for Lantern to deliver its spares."};
    private _clinicRow=["Carry clinic fuel · Lantern takes spares","Bring the fuel can to the Ouméré clinic clerk for one refill. "+_booking,"clinic","priorities","Take delivery"];
    private _options=if (_pump) then {[_yardRow,_clinicRow]} else {[_clinicRow,_yardRow]};
    {
        _x set [1,_availability+" "+(_x # 1)];
        if (_available && {_forEachIndex==0}) then {
            _x set [0,"Recommended · "+(_x # 0)]; _x set [1,_advice+" "+(_x # 1)];
        };
        _rows pushBack _x;
    } forEach _options;
};
_rows pushBack ["Leave the decision to Sela",_availability+" "+(["Lantern will take the workshop spares. Clinic fuel will need a volunteer.","Lantern will take the clinic fuel. Workshop spares will need a volunteer."] select _pump),"pass","priorities","Ask Sela"];
_rows
