// The board and its current assignment use only the published campaign view.
params ["_board","_atHQ"];
private _rows=[];
private _dispatch=_board getOrDefault ["priorities",[]];
private _field=_dispatch param [1,""];
private _route=_board get "fieldRoute";
private _busy=_board get "active" != "" || {_board get "campaignBusy"} || {_field!=""};
private _case=_board getOrDefault ["overdue",[]];
if (_case isNotEqualTo []) then {
    _case params ["_stage","_trip","_notes","_receipt"];
    if (_trip isNotEqualTo []) then {_busy=true};
    if (_atHQ && {!_busy}) then {
        if (_stage in ["offered","delegated"]) then {
            _rows pushBack ["Overdue at Nasua","Ema, Nasua workshop clerk: Miri missed her check-in. Meet me at Nasua workshop and bring her home so she can take spares here again. Our reserve fuel is in her van. If you pass, the station will check her last stop when free.","take","overdue","Take collection"];
            if (_stage=="offered") then {_rows pushBack ["Ask the station to check","Ema: The desk can check the last signed stop. Someone still has to bring Miri home.","delegate","overdue","Call station"]};
        };
        if (_receipt=="people" && {_stage=="closed"}) then {_rows pushBack ["Recover Miri's collection van","Ema: Miri made it home. Bring NAS 14 back from its last known stop to reopen the workshop fuel service.","recover","overdue","Take recovery"]};
    };
};
private _road=_board getOrDefault ["roadDuty",[]];
if (_atHQ && {!_busy} && {_road param [0,""]=="held"} && {_dispatch isNotEqualTo []} &&
    {_dispatch # 0=="" || {_dispatch # 8=="yard" && {_dispatch # 5=="waiting"} && {_dispatch # 7=="queued"}}}) then {
    private _booking=if (_road # 5) then {"LR CL01 is booked to carry our spares."} else {"I can book LR CL01 to carry our spares from La Rochelle."};
    _rows pushBack ["Open the road to Nasua","Sela Manu: "+_booking+" The post has been using the turning beside Nasua workshop. Go to the turning and get the approach open so I can send Koa with the load.","field","roadDuty","Take contract"];
    _rows pushBack ["Observe the Nasua turning","Sela Manu: Go to the turning beside Nasua workshop. Get eyes on the patrol and call me from Local actions. I'll hold the load here on your word.","observe","roadDuty","Take observation"];
    _rows pushBack ["Leave the Nasua run with Sela","Sela Manu: I'll keep the load booked. Koa and I can cover another district call while we wait. Come back here when you're ready.","defer","roadDuty","Leave with Sela"];
};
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
private _availability=if (_available) then {"Sela and Koa are free to take the other load in LR CL01."} else {"Sela and Koa have another duty. Their delivery must wait until they are free."};
if (!_busy && {_clinic=="waiting" && {_yard=="waiting"}}) then {
    private _armed=_board get "nasua"=="offered" && {_board get "northOperating"};
    private _yardTask=if (_armed) then {"Defend Nasua's repair crew"} else {"Deliver workshop spares to Nasua"};
    private _yardWork=if (_armed) then {"Hold the yard for Ana's crew, or bring the survivors out."} else {"Collect the parts case at the workshop pickup. Give it to the receiving clerk at Nasua mechanics' refuge."};
    private _yardRow=[_yardTask+([" · clinic run queued"," · Lantern takes fuel"] select _available),"Sela Manu: "+_yardWork+" The workshop waits for your crew. Lantern's delivery can stock one clinic refill.","yard","priorities",["Take delivery","Take defence"] select _armed];
    private _booking=if (_board getOrDefault ["transportPayment",0]>0) then {"Your team already booked its offroad."} else {"Nasua bookings wait for Lantern to deliver its spares."};
    private _clinicRow=["Carry clinic fuel"+([" · spares run queued"," · Lantern takes spares"] select _available),"Sela Manu: Collect the fuel can at the Ouméré depot bay and give it to the receiving clerk at Ouméré roadside clinic. It will stock one refill. "+_booking,"clinic","priorities","Take delivery"];
    private _options=if (_pump) then {[_yardRow,_clinicRow]} else {[_clinicRow,_yardRow]};
    {
        _x set [1,(_x # 1)+" "+_availability];
        if (_available && {_forEachIndex==0}) then {
            _x set [0,"Recommended · "+(_x # 0)]; _x set [1,(_x # 1)+" "+_advice];
        };
        _rows pushBack _x;
    } forEach _options;
};
_rows pushBack ["Leave the decision to Sela",_availability+" "+(["Lantern will take the workshop spares. Clinic fuel will need a volunteer.","Lantern will take the clinic fuel. Workshop spares will need a volunteer."] select _pump),"pass","priorities","Ask Sela"];
_rows
