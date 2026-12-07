// Called only by an occupied district tick. Keep the previous duty and the vehicle separate.
params ["_s"];
private _physical=AFW_shiftLocal getOrDefault ["truck",objNull];
if (!isNull _physical) then {call AFW_fnc_fieldSnapshot};
private _campaign=AFW_state get "campaign";
private _history=AFW_state get "shiftHistory";
private _old=_s getOrDefault ["ticket","LR-RELIEF-01"];
private _review=_campaign get "review";
if !(_old in _history) then {
    _history set [_old,[_s get "decision",_s getOrDefault ["next",""],+(_s getOrDefault ["enemy",[]]),+(_s getOrDefault ["returning",[]])]];
    _s set ["lastReview",_review];_s set ["rest",0];
};
private _rest=(_s getOrDefault ["rest",0])+1;_s set ["rest",_rest];
if (_rest<180 && {_review==_s get "lastReview"}) exitWith {};
_s set ["rest",0];_s set ["lastReview",_review];
private _north=(_campaign get "districts") get "north";private _post=_north get "post";
if (_north get "status"!="operating" || {count AFW_priorityRoadStops==0}) exitWith {};
private _base=(AFW_state get "anchors") get "stationRoad";private _yard=AFW_priorityRoadStops get "yard";
private _pos=_s getOrDefault ["position",_base];
if !(_s getOrDefault ["mobile",true] && {_s getOrDefault ["fuel",1]>0.01}) exitWith {};
private _arrivals=_s getOrDefault ["atNasua",(_s getOrDefault ["enemy",[]])-(_s getOrDefault ["returning",[]])];
private _fit=_arrivals select {private _r=_post getOrDefault [_x,[]];_r isNotEqualTo [] && {_r # 0=="fit"} && {_r # 2=="post"}};
private _atBase=_pos distance2D _base<80;private _atYard=_pos distance2D _yard<80;
private _serial=(_s getOrDefault ["serial",1])+1;private _ticket=format ["LR-SHIFT-%1",_serial];
private _mileage=_s getOrDefault ["distance",if (_atYard && {"origin" in _s}) then {(_s get "origin") distance2D _pos} else {0}];
// An inspection comes due after a kilometre driven, or when the tank is low.
private _service=_atYard && {count _fit>=2} && {_mileage>=1000 || {_s getOrDefault ["fuel",1]<0.35}};
private _relief=_atBase && {count _fit<2} && {(_s getOrDefault ["serviceDone",false]) || {(AFW_state get "roadDuty") getOrDefault ["control",""]=="held"}};
if (!_service && {!_relief}) exitWith {_s set ["reviewNote","Hold the available vehicle and crew."]};
private _ids=[];
if (_service) then {
    _ids=_fit select [0,2];{(_post get _x) set [2,_ticket]} forEach _ids;
} else {
    private _op=createHashMapFromArray [["id",_ticket],["district","north"]];
    _ids=[_op,"reserve",2] call AFW_fnc_campaignDuty;
};
if (count _ids!=2) exitWith {_s set ["reviewNote","No two available crew at the vehicle."]};
private _goal=[_yard,_base] select _service;private _actors=createHashMap;
{_actors set [_x,["B_T_Soldier_F","enemy",+_pos,0,0,true]]} forEach _ids;
{_s deleteAt _x} forEach ["freightPath","freightRouteFailed","freightReason","approach","serviceDone","watchAid","contactStarted","remoteElapsed","contactRisk","remoteSettled"];
AFW_shiftLocal deleteAt "freightSearch";
{_s set _x} forEach [["ticket",_ticket],["serial",_serial],["order",["relief","service"] select _service],["decision",["relieve the Nasua turning","return LR 17 for station service"] select _service],["origin",+_pos],["position",+_pos],["destination",+_goal],["actors",_actors],["enemy",_ids],["seated",+_ids],["allies",[]],["returning",[]],["age",0],["phase","outbound"],["lastOdo",+_pos],["distance",_mileage],["atNasua",_arrivals-_ids]];
_s getOrDefault ["fuel",1,true];_s getOrDefault ["damage",0,true];_s getOrDefault ["mobile",true,true];_s getOrDefault ["heading",_pos getDir _goal,true];
diag_log format ["[AFW] Next shift %1 | %2 | LR 17 | %3",_ticket,_s get "decision",_ids];
