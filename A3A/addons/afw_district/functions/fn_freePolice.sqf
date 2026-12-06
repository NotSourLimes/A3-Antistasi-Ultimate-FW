params ["_visitors"];
if (!isServer || {isRemoteExecuted} || {_visitors isEqualTo []}) exitWith {};
private _book=AFW_state get "loanBook";
private _sites=AFW_state get "streetSites";
if (count _sites<3) exitWith {};
{
    _x params ["_id","_place","_owner","_name","_bay"];
    private _rec=_book getOrDefault [_id,createHashMap,true];
    if (count _rec==0) then {
        private _spot=(_place getPos [5,90]) findEmptyPosition [0,16,"C_Quadbike_01_F"];
        if (_spot isEqualTo [] || {surfaceIsWater _spot}) then {continue};
        {_rec set _x} forEach [["home",+_spot],["position",+_spot],["heading",0],["damage",0],["fuel",1],["permit",""],["last",""],["case",""],["name",_name],["bay",+_bay]];
    };
    private _passing=AFW_shiftLocal getOrDefault ["truck",objNull];
    if (alive _owner && {alive _passing} && {abs speed _passing>3} && {_rec get "case" in ["","closed"]} && {_owner distance2D _place<65}) then {
        private _seen=[lifeState _owner!="INCAPACITATED",_owner distance _passing,cos ((_owner getDir _passing)-getDir _owner),[_owner,"VIEW",_passing] checkVisibility [eyePos _owner,aimPos _passing],fog] call AFW_fnc_witnessEvidence;
        if (_seen!="") then {
            private _shift=AFW_state get "shift";
            ["resident/"+_id+"/"+(_shift getOrDefault ["ticket","LR-RELIEF-01"]),"Roadside resident",getPosATL _owner,format ["%1: %2",_name,["Something large went past the stand.","I saw a transport truck pass the stand."] select (_seen=="clear")]] call AFW_fnc_fieldIntel;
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
        if (isNull _driver) then {_rec set ["last",""]};
        if (_driver in _visitors) then {
            private _uid=getPlayerUID _driver;if (_uid=="") then {_uid=netId _driver};
            if (_uid!=(_rec get "last") && {_rec get "case" in ["","closed"]} && {_uid!=(_quad getVariable ["ownerX",""])} && {alive _owner} &&
                {lifeState _owner!="INCAPACITATED"} && {behaviour _owner!="COMBAT"} && {_owner distance2D _place<65}) then {
                private _e=[true,_owner distance _driver,cos ((_owner getDir _driver)-getDir _owner),[_owner,"VIEW",_quad] checkVisibility [eyePos _owner,eyePos _driver],fog] call AFW_fnc_witnessEvidence;
                if (_e!="") then {
                    private _serial=(_rec getOrDefault ["serial",0])+1;_rec set ["serial",_serial];
                    _rec set ["suffix",if (_serial==1) then {_id} else {_id+"-"+str _serial}];
                    _rec set ["case","witnessed"];_rec set ["evidence",_e];_rec set ["at",getPosATL _owner];_rec set ["time",+date];_rec set ["age",0];
                    _rec set ["subject",["",_uid] select (_e=="clear")];
                };
            };
            _rec set ["last",_uid];
        };
        if (!_near && {isNull driver _quad} && {crew _quad isEqualTo []}) then {call AFW_fnc_fieldSnapshot;deleteVehicle _quad;AFW_shiftLocal deleteAt _id};
    };
    private _status=_rec get "case";
    if (_status=="witnessed" && {alive _owner} && {lifeState _owner!="INCAPACITATED"} && {behaviour _owner!="COMBAT"}) then {
        _rec set ["age",(_rec get "age")+1];
        if (_rec get "age">=4) then {
            _rec set ["case","queued"];
            private _account=["Someone drove my quad away. I couldn't identify the driver.","I recognised the PMC driver taking my quad. Speak to the station before asking me for the keys."] select (_rec get "evidence"=="clear");
            ["loan-"+(_rec get "suffix"),_name,_rec get "at",_account,_rec get "time"] call AFW_fnc_fieldIntel;
        };
    };
    private _caseId="LOAN-"+(_rec getOrDefault ["suffix",_id]);
    if (_status=="queued" && {AFW_state get "duty"=="station"} && {AFW_state get "active"!="momea"} && {count (["police"] call AFW_fnc_groupUnits)==2}) then {
        _rec set ["case","assigned"];_rec set ["age",0];
        AFW_state set ["civilEndpoint",+(_rec get "bay")];AFW_state set ["civilScene",+(_rec get "at")];
        AFW_state set ["dutyCase",_caseId];AFW_state set ["dutyMotion",[[],0]];AFW_state set ["duty","outbound"];
        ["dispatched","Station assigned the existing duty car to a resident's quad enquiry."] call AFW_fnc_logDuty;
    };
    if (_status=="assigned") then {
        private _age=(_rec get "age")+1;_rec set ["age",_age];
        if (AFW_state get "dutyCase"!=_caseId || {AFW_state get "duty"=="unavailable"}) then {_rec set ["case","queued"]} else {
            if (AFW_state get "duty"=="attending" || {_age>=300}) then {
                private _onsite=AFW_state get "duty"=="attending";
                _rec set ["case","desk"];
                ["loan-desk-"+(_rec get "suffix"),"La Rochelle station",_rec get "bay",["Crew delayed. Bring the quad back and speak to the station.","We reached the reported location. Return the quad and speak to the station."] select _onsite] call AFW_fnc_fieldIntel;
                AFW_state set ["duty","returning"];AFW_state set ["dutyMotion",[[],0]];
            };
        };
    };
} forEach [["MOM",(_sites # 2) # 1,AFW_objects getOrDefault [(AFW_profile get "streetIds") # 1,objNull],"Toma Ratu",(AFW_state get "anchors") get "enquiryRoad"],
    ["NAS",(call AFW_fnc_overdueView) # 4,AFW_overdueObjects getOrDefault ["clerk",objNull],"Ema Viri",AFW_priorityRoadStops get "yard"]];
