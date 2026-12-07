params ["_visitors"];
if (!isServer || {isRemoteExecuted} || {_visitors isEqualTo []}) exitWith {};
private _s=AFW_state get "shift";
private _phase=_s getOrDefault ["phase","waiting"];
if (_phase=="closed") exitWith {[_s] call AFW_fnc_shiftReview};
private _north=(((AFW_state get "campaign") get "districts") get "north");
private _post=_north get "post";
private _watch=(((AFW_state get "campaign") get "teams") get "Harbour Watch");
private _ticket=_s getOrDefault ["ticket","LR-RELIEF-01"];
private _roster=AFW_state get "roster";
if (_phase=="waiting") exitWith {
    private _age=(_s getOrDefault ["clock",0])+1;_s set ["clock",_age];
    if (_age<95 || {count AFW_priorityRoadStops==0}) exitWith {};
    private _road=AFW_state get "roadDuty";
    private _guards={_x # 0=="fit" && {_x # 2=="NAS-WATCH"}} count values _post;
    if (_north get "status"!="operating" || {_road getOrDefault ["control",""]!="held"} || {_guards>=2}) exitWith {
        _s set ["phase","closed"];_s set ["decision","remain at post"];
    };
    private _dest=AFW_priorityRoadStops get "yard";
    private _origin=(AFW_state get "anchors") get "stationRoad";
    private _op=createHashMapFromArray [["district","north"],["id",_ticket],["enemyDuty",""],["enemy",[]]];
    private _ids=[_op,"reserve",2] call AFW_fnc_campaignDuty;
    if (count _ids!=2) exitWith {_s set ["phase","closed"];_s set ["decision","no spare crew"]};
    private _actors=createHashMap;
    {_actors set [_x,["B_T_Soldier_F","enemy",+_origin,0,0,true]]} forEach _ids;
    private _allies=[];
    if (_watch # 0=="" && {_watch # 2==""} && {AFW_state get "nasua"=="offered"} && {daytime>=6 && {daytime<18}}) then {
        private _available=(keys AFW_specs) select {private _rec=_roster getOrDefault [_x,[]];(AFW_specs get _x) # 0=="allies" && {_rec isNotEqualTo [] && {_rec # 0 && {_rec # 3<0.46}}}};
        if (_available isNotEqualTo []) then {
            _watch set [2,_ticket];_allies=_available;
            {private _r=_roster get _x;_actors set [_x,[(AFW_specs get _x) # 1,"ally",+(_r # 1),_r # 2,_r # 3,true]]} forEach _allies;
            ["watch-shift","Harbour Watch",_dest,"We are covering the workshop opening. We cannot escort another crew this shift."] call AFW_fnc_fieldIntel;
        };
    };
    {_s set _x} forEach [["ticket",_ticket],["order","relief"],["phase","outbound"],["decision","relieve the Nasua turning"],["origin",+_origin],["destination",+_dest],["position",+_origin],["heading",_origin getDir _dest],
        ["enemy",_ids],["allies",_allies],["actors",_actors],["seated",+_ids],["damage",0],["mobile",true],["fuel",1],["age",0],["returning",[]]];
    diag_log format ["[AFW] Shift ordered %1 %2 to Nasua | Harbour Watch %3",_ticket,_ids,_allies];
};
// Close the preceding interval under its previous owner before streaming any actor.
if (_phase=="contact" && {_s getOrDefault ["order","relief"]=="relief"}) then {[_s] call AFW_fnc_contactInterval};
[_s,_visitors] call AFW_fnc_reliefWorld;
private _members=_s get "actors";private _dest=_s get "destination";private _origin=_s get "origin";private _pos=_s get "position";
private _walk={
    params ["_id","_goal","_step"];
    private _r=_members get _id;
    if (!(_r # 5) || {_id in AFW_reliefObjects}) exitWith {};
    private _p=_r # 2;_r set [2,_p getPos [_step min (_p distance2D _goal),_p getDir _goal]];
};
private _age=(_s get "age")+1;_s set ["age",_age];
private _releaseWatch={
    {
        private _r=_members get _x;private _saved=_roster get _x;
        if (count _r>6) then {_saved set [6,+(_r # 6)]};
        _saved set [0,_r # 5];_saved set [1,+(_r # 2)];_saved set [3,_r # 4];
        private _u=AFW_reliefObjects getOrDefault [_x,objNull];
        if (!isNull _u) then {
            if (alive _u && {_visitors findIf {_x distance2D _u<160}>=0}) then {
                if (_u getVariable ["AFW_escortGroup",false]) then {
                    _u forceWalk false;_u setVariable ["AFW_escortGroup",false];
                    private _group=AFW_reliefGroups getOrDefault ["ally",grpNull];if (!isNull _group) then {[_u] joinSilent _group};
                };
                _u setVariable ["AFW_actorId",_x,true];AFW_objects set [_x,_u];AFW_groups set ["allies",group _u];
            } else {deleteVehicle _u};
            AFW_reliefObjects deleteAt _x;
        };
        _members deleteAt _x;
    } forEach (_s get "allies");
    if (_watch # 2==_ticket) then {
        _watch set [2,""];
        private _fitNames=(_s get "allies") select {private _r=_roster get _x;_r # 0 && {_r # 3<0.46}};
        private _names=_fitNames apply {(AFW_specs get _x) # 5};
        if ((_s get "allies") findIf {(_roster get _x) # 0}>=0) then {
        ["watch-return/"+_ticket,"Harbour Watch",_refuge,format ["Workshop shift accounted for. Available for duty: %1. %2",if (_names isEqualTo []) then {"nobody"} else {_names joinString ", "},["The two-person escort must wait.","Our pair can take an escort duty."] select (count _names>=2)]] call AFW_fnc_fieldIntel;
        };
    };
    _s set ["allies",[]];
};
private _refuge=(AFW_state get "anchors") get "refuge";
private _aid=_s getOrDefault ["watchAid",createHashMap];
if (count _aid>0) then {["tick",objNull,objNull,_visitors] call AFW_fnc_watchAid};
if (_s getOrDefault ["watchReturning",false]) then {
    private _atRefuge=true;
    {private _r=_members get _x;if (_r # 5) then {
        if (_x==_aid getOrDefault ["id",""] && {_aid get "stage" in ["walking","desk","released"]}) then {
            if (_aid get "stage"!="released") then {_atRefuge=false};
            continue
        };
        [_x,_refuge,3] call _walk;
        if ((_r # 2) distance2D _refuge>18) then {_atRefuge=false};
    }} forEach (_s get "allies");
    if (_atRefuge) then {call _releaseWatch;_s set ["watchReturning",false]};
};
if (_phase=="outbound") then {
    {[_x,_dest,3] call _walk} forEach (_s get "allies");
    if (isNull (AFW_shiftLocal getOrDefault ["truck",objNull]) && {_s get "mobile"} && {(_s get "seated") isNotEqualTo []}) then {
        _pos=[_s,_pos,_dest,AFW_shiftLocal] call AFW_fnc_priorityRoad;
        _s set ["position",+_pos];{(_members get _x) set [2,+_pos]} forEach (_s get "seated");
    };
    [if (_ticket=="LR-RELIEF-01") then {"lr17-passage"} else {_ticket},"transport vehicle",_pos,AFW_shiftLocal getOrDefault ["truck",objNull]] call AFW_fnc_cameraSample;
    private _last=_s getOrDefault ["lastOdo",_s get "origin"];
    _s set ["distance",(_s getOrDefault ["distance",0])+(_last distance2D _pos)];
    _s set ["lastOdo",+_pos];
    if (_pos distance2D _dest>=60 && {_pos distance2D _dest<=125}) then {_s set ["approach",+_pos]};
    private _stranded=(_s get "seated") isEqualTo [] && {isNull (AFW_shiftLocal getOrDefault ["truck",objNull])};
    if (_pos distance2D _dest<32 || {_stranded} || {!(_s get "mobile")} || {_s getOrDefault ["freightRouteFailed",false]} || {_north get "status"!="operating"} || {(_s get "enemy") findIf {(_members get _x) # 5}<0}) then {
        _s set ["phase","contact"];_s set ["age",0];_s set ["seated",[]];
    };
};
if (_phase=="contact") then {
    if (_s getOrDefault ["order","relief"]=="service") exitWith {
        private _arrived=_pos distance2D _dest<32 && {_s get "mobile"} && {_north get "status"=="operating"};
        if (_arrived) then {
            _s set ["distance",0];_s set ["fuel",1];
            private _truck=AFW_shiftLocal getOrDefault ["truck",objNull];if (!isNull _truck) then {_truck setFuel 1};
        };
        private _home=if (_arrived) then {_dest} else {_origin};
        _s set ["origin",+_home];_s set ["returning",+(_s get "enemy")];
        _s set ["serviceDone",_arrived];_s set ["phase","return"];_s set ["age",0];
    };
    if (_s getOrDefault ["contactStarted",false] && {_age<100} && {_north get "status"=="operating"}) exitWith {};
    private _returning=[];
    {
        private _r=_members get _x;private _entry=_post getOrDefault [_x,["lost",0,""]];
        if (!(_r # 5)) then {_entry set [0,"lost"];_entry set [2,""]} else {
            if (_r # 4<0.46 && {(_r # 2) distance2D _dest<60} && {_north get "status"=="operating"}) then {_entry set [2,"NAS-WATCH"]} else {_returning pushBack _x};
        };
    } forEach (_s get "enemy");
    _s set ["returning",_returning];_s set ["phase","return"];_s set ["age",0];_s set ["watchReturning",(_s get "allies") isNotEqualTo []];
};

if (_phase=="return") then {
    private _waiting=false;
    {
        private _r=_members get _x;private _entry=_post getOrDefault [_x,["lost",0,""]];
        if (_entry # 2!=_ticket) then {continue};
        if (_r # 5) then {[_x,_origin,5] call _walk};
        if (!(_r # 5) || {(_r # 2) distance2D _origin<32}) then {
            _entry set [0,if !(_r # 5) then {"lost"} else {["fit","recovering"] select (_r # 4>=0.46)}];
            if (_entry # 0=="recovering") then {_entry set [1,2]};
            private _backAtYard=_s getOrDefault ["order","relief"]=="service" && {!(_s get "serviceDone")} && {_entry # 0!="lost"};
            _entry set [2,["","post"] select _backAtYard];
            if (_backAtYard) then {(_s get "atNasua") pushBackUnique _x};
            private _unit=AFW_reliefObjects getOrDefault [_x,objNull];if (!isNull _unit) then {deleteVehicle _unit;AFW_reliefObjects deleteAt _x};_members deleteAt _x;
        } else {_waiting=true};
    } forEach (_s get "returning");
    if (!_waiting) then {
        if (_s getOrDefault ["order","relief"]=="service") exitWith {
            _s set ["next",["service deferred","LR 17 inspected and refuelled at station"] select (_s get "serviceDone")];
            _s set ["phase","closed"];
        };
        private _fit=(_s get "enemy") select {private _e=_post getOrDefault [_x,["lost",0,""]];_e # 0=="fit" && {_e # 2=="NAS-WATCH"} && {(_members get _x) # 5}};
        private _can=count _fit>=2 && {_north get "status"=="operating"};
        if (_can) then {{(_post get _x) set [2,"NAS-PATROL"]} forEach _fit};
        _north set ["turningLog",[_ticket,+date,+_fit,_can]];
        _s set ["next",["patrol held for lack of crew","paired road patrol"] select _can];
        _s set ["patrolStop",_s getOrDefault ["approach",+_dest]];_s set ["phase",["hold","patrol"] select _can];_s set ["age",0];
        diag_log format ["[AFW] Relief settlement | fit at Nasua %1 | %2",_fit,_s get "next"];
    };
};
if (_phase in ["patrol","hold"]) then {
    private _complete=true;
    {
        private _entry=_post getOrDefault [_x,["lost",0,""]];private _r=_members getOrDefault [_x,[]];
        if (!(_entry # 2 in ["NAS-WATCH","NAS-PATROL"]) || {_r isEqualTo []}) then {continue};
        if (!(_r # 5)) then {_entry set [0,"lost"];_entry set [2,""];continue};
        if (_phase=="patrol") then {[_x,_s get "patrolStop",3] call _walk;if (((_members get _x) # 2) distance2D (_s get "patrolStop")>20) then {_complete=false}};
    } forEach (_s get "enemy");
    private _inView=(values AFW_reliefObjects) findIf {private _u=_x;alive _u && {_visitors findIf {_x distance2D _u<170}>=0}}>=0;
    if ((_complete || {_north get "status"!="operating"}) && {!_inView} && {!(_s getOrDefault ["watchReturning",false])}) then {
        {private _e=_post getOrDefault [_x,["lost",0,""]];if (_e # 2 in ["NAS-WATCH","NAS-PATROL"]) then {_e set [2,"post"];if ((_members get _x) # 4>=0.46) then {_e set [0,"recovering"];_e set [1,2]}}} forEach (_s get "enemy");
        {deleteVehicle _y} forEach AFW_reliefObjects;AFW_reliefObjects=createHashMap;
        {if (!isNull _y) then {deleteGroup _y}} forEach AFW_reliefGroups;AFW_reliefGroups=createHashMap;
        _s set ["atNasua",(_s get "enemy") select {private _e=_post get _x;_e # 2=="post"}];
        _s set ["phase","closed"];
    };
};
