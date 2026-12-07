// Publish the confirmed stop. Dispatch has no live tracker in the collection van.
private _case = AFW_state get "overdue";
private _stage = _case get "stage";
private _sites = AFW_state get "anchors";
private _desk = (_sites get "yard") getPos [15,100];
private _shelter = _sites get "refuge";
private _open = daytime >= 7 && {daytime < 18};
private _witness = [_shelter,_desk] select _open;
private _call=_case getOrDefault ["deskCall",[]];
private _fresh=_call isNotEqualTo [] && {(AFW_state getOrDefault ["fieldClock",0])-(_call # 1)<=75} && {_open};
private _shift=AFW_state getOrDefault ["shift",createHashMap];
private _warning=(AFW_state getOrDefault ["fieldReports",createHashMap]) getOrDefault ["contact/"+(_shift getOrDefault ["ticket","LR-RELIEF-01"]),[]];
private _watchWarned=_warning isNotEqualTo [] && {(AFW_state getOrDefault ["fieldClock",0])-(_warning param [6,-1000])<=90};
private _invite=_fresh && {_call # 0=="available"} && {!_watchWarned};
private _last=if (_call isEqualTo []) then {""} else {private _d=_call # 2;format [" Last call %1/%2 %3. %4",_d # 2,_d # 1,[_d # 3+(_d # 4)/60,"HH:MM"] call BIS_fnc_timeToString,_call # 3]};
private _message=if (_invite) then {_last} else {
    if (_fresh) then {_last+" You can leave and ask the station for Miri's signed stop from Local actions."}
    else {if (_call isNotEqualTo [] && {_call # 0!="available"}) exitWith {"The last warning has not been updated."+_last+" No current appointment."}; "Nasua workshop desk, 07:00–18:00. No current appointment. You can follow dated district road reports. For an open collection, ask the station for the signed stop in Local actions."}
};
if (_watchWarned) then {
    private _when=_warning # 1;
    _message=format ["Harbour Watch reported contact at %1, grid %2. The desk appointment is on hold. You can withdraw and ask the station for Miri's signed stop.",[_when # 3+(_when # 4)/60,"HH:MM"] call BIS_fnc_timeToString,_warning # 2];
};
private _route = switch (_stage) do {
    case "clerk": {[if (_invite) then {_desk} else {[]},if (_invite) then {_desk} else {[]},"Nasua collection enquiry",_message,false]};
    case "witness": {
        private _place = ["Nasua mechanics' refuge","Nasua workshop desk"] select _open;
        private _resident = AFW_overdueObjects getOrDefault ["resident",objNull];
        if (alive _resident) then {_witness = getPosATL _resident};
        [_witness,_witness,_place,"Ask Niko where he saw the van, or read the collection book at Nasua workshop.",false]
    };
    case "search": {[_shelter,_shelter,"Nasua mechanics' refuge","Find Miri Varo beside the collection van marked NAS 14. Speak to her.",false]};
    case "walk";
    case "drive": {[_desk,_desk,"Nasua workshop desk",["Walk Miri to the workshop desk. The van can wait.","Drive NAS 14 to the workshop desk with Miri aboard."] select (_stage=="drive"),true]};
    case "recovery": {private _pos=_case get "lastSeen"; [_pos,_pos,"Nasua collection van","Bring NAS 14 back to the workshop desk and park beside the collection book.",true]};
    default {[]};
};
if (_stage in ["walk","drive","recovery","witness"] && {_watchWarned || {_fresh && {!_invite}}}) then {
    _route set [0,[]];_route set [1,[]];_route set [3,_message];_route set [4,false];
};
[_stage,_route,+(_case get "reports"),_case get "receipt",_desk,_case get "station",_case get "receipt"=="both" && {!(_case getOrDefault ["issued",false])},call AFW_fnc_workshopDesk,_invite,_message]
