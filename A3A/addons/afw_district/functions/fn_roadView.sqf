private _road=AFW_state getOrDefault ["roadDuty",createHashMap];
if (count _road==0) exitWith {[]};
private _p=AFW_state get "priorities";
private _control=_road get "control";
private _plan=_road get "plan";
private _route=[];
if (AFW_state get "active"=="road") then {
    private _site=_road get "site";
    private _text=if (_plan=="observe") then {"Get eyes on the patrol at the Nasua workshop turning. Open Local actions and report it to Sela."}
        else {"Reach the Nasua workshop turning. Contest the patrol's hold until its surviving members leave the approach."};
    _route=[_site,(AFW_state get "anchors") get "refuge","Nasua workshop turning",_text,true];
};
private _booked=_road get "booking";
private _status=if (!_booked) then {"Sela has an outstanding request to bring spares from La Rochelle to Nasua."} else {
    switch (_p get "motor") do {
        case "arrived": {"LR CL01 delivered the spares to Nasua workshop. The supplier can take offroad bookings."};
        case "travelling": {"Sela and Koa have LR CL01 on the road to Nasua workshop."};
        case "covered": {"The workshop received its spares separately. The motor pool closed this trip."};
        case "interrupted": {"LR CL01 missed the delivery. The reserve load can be recovered."};
        default {if (_control=="held") then {"Sela is holding the booked Nasua spares load. LR CL01 can take another district call."} else {"The approach is open. Sela can send the booked load when LR CL01 and its crew are free."}};
    }
};
[_control,_plan,_route,_status,+(_road get "reports"),_booked]
