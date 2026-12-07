params ["_visitors"];
if (!isServer || {isRemoteExecuted} || {_visitors isEqualTo []}) exitWith {};
private _book=AFW_state get "loanBook";
private _sites=AFW_state get "streetSites";
if (count _sites<3) exitWith {};
{
    _x params ["_id","_place","_owner","_name","_bay","_neighbour"];
    private _awake={params ["_person"];alive _person && {lifeState _person!="INCAPACITATED"} && {behaviour _person!="COMBAT"}};
    private _sight={params ["_person","_subject","_ignore",["_range",28]];
        if !([_person] call _awake) exitWith {""};
        [true,_person distance _subject,cos ((_person getDir _subject)-getDir _person),[_person,"VIEW",_ignore] checkVisibility [eyePos _person,aimPos _subject],fog,_range] call AFW_fnc_witnessEvidence
    };
    private _rec=_book getOrDefault [_id,createHashMap,true];
    if (count _rec==0) then {
        private _spot=(_place getPos [5,90]) findEmptyPosition [0,16,"C_Quadbike_01_F"];
        if (_spot isEqualTo [] || {surfaceIsWater _spot}) then {continue};
        {_rec set _x} forEach [["home",+_spot],["position",+_spot],["heading",0],["damage",0],["fuel",1],["permit",""],["last",""],["case",""],["name",_name],["bay",+_bay]];
    };
    private _passing=AFW_shiftLocal getOrDefault ["truck",objNull];
    if (sunOrMoon>0.25 && {alive _passing} && {abs speed _passing>3} && {_owner distance2D _place<65} && {alive _owner}) then {
        private _s=AFW_state get "shift";private _event="resident/"+_id+"/"+(_s getOrDefault ["ticket","LR-RELIEF-01"]);
        private _memory=_rec getOrDefault ["roadMemory",[]];
        if ((_memory param [0,""])!=_event) then {
            private _seen=[_owner,_passing,_passing,84] call _sight;
            if (_seen!="") then {
                private _v=velocity _passing;
                private _bearing=(((_v # 0) atan2 (_v # 1))+360) mod 360;
                private _direction=["north","northeast","east","southeast","south","southwest","west","northwest"] # ((round (_bearing/45)) mod 8);
                private _account=format ["%1: %2 went %3 past my stand. I lost sight of it along the road.",_name,["Something large","A transport truck"] select (_seen=="clear"),_direction];
                _rec set ["roadMemory",[_event,+date,mapGridPosition _owner,_account,_name,getPosATL _owner,AFW_state get "fieldClock"]];
                diag_log format ["[AFW] Private road memory %1 | %2 | %3 | at %4",_event,_name,_seen,date];
            };
        };
    };
    private _quad=AFW_shiftLocal getOrDefault [_id,objNull];
    private _near=_visitors findIf {_x distance2D (_rec get "position")<200}>=0;
    if (_near && {isNull _quad}) then {
        _quad=createVehicle ["C_Quadbike_01_F",_rec get "position",[],0,"NONE"];_quad setDir (_rec get "heading");_quad setDamage (_rec get "damage");_quad setFuel (_rec get "fuel");
        _quad setVariable ["AFW_loanId",_id,true];_quad setVariable ["ownerX",_rec get "permit",true];AFW_shiftLocal set [_id,_quad];
    };
    if (!isNull _quad) then {
        private _driver=driver _quad;_rec set ["position",getPosATL _quad];
        if (isNull _driver) then {
            _rec set ["last",""];
            if (_rec get "case"=="unreported" && {_quad distance2D (_rec get "home")<20}) then {_rec set ["case","closed"]};
        };
        if (_driver in _visitors) then {
            private _uid=getPlayerUID _driver;if (_uid=="") then {_uid=netId _driver};
            if (_uid!=(_rec get "last") && {_rec get "case" in ["","closed","unreported"]}) then {
                private _ownerSeen=[_owner,_driver,_quad] call _sight;
                private _otherSeen=[_neighbour,_driver,_quad] call _sight;
                [_rec,_id,_ownerSeen,_otherSeen,_uid,getPosATL _quad,date,_uid==(_rec get "permit"),_rec getOrDefault ["slip",[]],AFW_state get "fieldClock"] call AFW_fnc_quadObservation;
            };
            _rec set ["last",_uid];
        };
        if (!_near && {isNull driver _quad} && {crew _quad isEqualTo []}) then {call AFW_fnc_fieldSnapshot;deleteVehicle _quad;AFW_shiftLocal deleteAt _id};
    };
    private _status=_rec get "case";
    if (_status in ["","closed","unreported"] && {_rec get "permit"==""} && {[_owner] call _awake} && {_owner distance2D (_rec get "home")<9} && {[_owner,"VIEW"] checkVisibility [eyePos _owner,ATLToASL ((_rec get "home") vectorAdd [0,0,0.5])]>0.3} && {(_rec get "position") distance2D (_rec get "home")>35}) then {
        [_rec,_id,"missing","","",_rec get "home",date,false,[],AFW_state get "fieldClock"] call AFW_fnc_quadObservation;
    };
    private _caller=if (_rec getOrDefault ["caller","owner"]=="owner") then {_owner} else {_neighbour};
    if (_status=="witnessed" && {[_caller] call _awake}) then {
        _rec set ["age",(_rec get "age")+1];
        if (_rec get "age">=4) then {
            _rec set ["case","queued"];_rec set ["queuedAt",AFW_state get "fieldClock"];
            diag_log format ["[AFW] Private station call LOAN-%1 | %2 | %3 | source %4",_rec get "suffix",_rec get "caller",_rec get "evidence",_rec get "accounts"];
        };
    };
    private _caseId="LOAN-"+(_rec getOrDefault ["suffix",_id]);
    if (_status=="assigned") then {
        private _age=(_rec get "age")+1;_rec set ["age",_age];
        if (AFW_state get "dutyCase"!=_caseId || {AFW_state get "duty"=="unavailable"}) then {_rec set ["case","queued"]} else {
            if (AFW_state get "duty"=="attending" || {_age>=300}) then {
                private _onsite=AFW_state get "duty"=="attending";
                _rec set ["case","desk"];
                _rec set ["visited",_onsite];
                AFW_state set ["duty","returning"];AFW_state set ["dutyMotion",[[],0]];
            };
        };
    };
} forEach [["MOM",(_sites # 2) # 1,AFW_objects getOrDefault [(AFW_profile get "streetIds") # 1,objNull],"Toma Ratu",(AFW_state get "anchors") get "enquiryRoad",AFW_objects getOrDefault [(AFW_profile get "streetIds") # 0,objNull]],
    ["NAS",(call AFW_fnc_overdueView) # 4,AFW_overdueObjects getOrDefault ["clerk",objNull],"Ema Viri",AFW_priorityRoadStops get "yard",AFW_overdueObjects getOrDefault ["resident",objNull]]];

if (AFW_state get "duty"!="station" || {AFW_state get "active"=="momea"} || {count (["police"] call AFW_fnc_groupUnits)!=2} || {!canMove (AFW_objects getOrDefault [AFW_profile get "carId",objNull])}) exitWith {};
private _waiting=((keys _book) select {(_book get _x) get "case"=="queued"}) apply {[(_book get _x) getOrDefault ["queuedAt",-1],_x]};
if (_waiting isEqualTo []) exitWith {};
_waiting sort true;
private _rec=_book get (_waiting # 0 # 1);
_rec set ["case","assigned"];_rec set ["age",0];
AFW_state set ["civilEndpoint",+(_rec get "bay")];AFW_state set ["civilScene",+(_rec get "at")];
AFW_state set ["dutyCase","LOAN-"+(_rec get "suffix")];AFW_state set ["dutyMotion",[[],0]];AFW_state set ["duty","outbound"];
["dispatched","Station sent its current crew to the reported stand."] call AFW_fnc_logDuty;
