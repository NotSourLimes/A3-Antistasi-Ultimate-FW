// A client can only request one currently advertised action, at its advertised place.
params ["_actor","_command","_solo"];
if (!isServer || {isRemoteExecuted} || {!isNull objectParent _actor}) exitWith { "" };
private _near = ((call AFW_fnc_campaignView) # 1) findIf {
    _x params ["_label","_code","_position","_radius","_soloOnly"];
    _code == _command && {!_soloOnly || {_solo}} && {
        _actor distance2D (if (_position isEqualTo []) then {getPosATL mapX} else {_position}) <= _radius
    }
};
if (_near < 0) exitWith {
    if (_command in ["depot","depotField","escort","hear","fight","guideDepot"]) then {
        ["field",_command,"requested","unavailable",format ["actor %1 at %2; check current task",netId _actor,getPosATL _actor]] call AFW_fnc_campaignLog;
    };
    "That choice is no longer available here. Open the field tablet for the current task."
};
private _campaign = AFW_state get "campaign";
private _active = _campaign get "active";
private _teams = _campaign get "teams";
private _districts = _campaign get "districts";
(_command splitString "/") params ["_action",["_id",""],["_townId",""],["_team",""]];
if (_action in ["practice","lastShift","islandPractice","civic","depot","depotField","council","recovery","assist","lead"] && {((AFW_state getOrDefault ["overdue",createHashMap]) getOrDefault ["stage","offered"]) in ["clerk","witness","search","walk","drive","recovery"]}) exitWith {"Finish Miri’s collection first."};
private _north = (AFW_campaignWorld # 0) # 0;
private _south = (AFW_campaignWorld # 1) # 0;
private _east = (AFW_campaignWorld # 2) # 0;
private _eastTown = (AFW_campaignWorld # 2 # 2 # 0) # 0;
private _isDepot = _active getOrDefault ["kind",""] == "depot";
private _northTown = (AFW_campaignWorld # 0 # 2 # 1) # 0;
private _southTown = (AFW_campaignWorld # 1 # 2 # 0) # 0;
private _activeId = _active getOrDefault ["id",""];
if (_action in ["practice","lastShift","islandPractice"] && {((_teams get "Lantern Liaison") # 2)=="district-freight"}) exitWith {"Lantern Liaison is on the dispatch run. Stage a different exercise in a fresh slot."};

if (_action in ["travel","return"]) exitWith {
    [_actor,["onward","hq"] select (_action == "return"),_solo] call AFW_fnc_travelField
};
if (_action in ["postTravel","deskTravel","refugeTravel","assemblyTravel"]) exitWith {
    private _target = switch (_action) do {
        case "assemblyTravel": {call AFW_fnc_assemblySite};
        case "postTravel": { (AFW_campaignWorld select (AFW_campaignWorld findIf {_x # 0 == _id})) # 4 };
        case "deskTravel";
        case "refugeTravel": { ((AFW_campaignWorld select (AFW_campaignWorld findIf {_x # 0 == _id})) # 5) get (["meeting","refuge"] select (_action == "refugeTravel")) };
        default {_active get "rally"};
    };
    private _drop = _target findEmptyPosition [4,24,typeOf _actor];
    if (_drop isEqualTo [] || {surfaceIsWater _drop}) exitWith {"Follow the map marker. No clear drop-off was found."};
    _actor setPosATL _drop;
    "Check the map and field tablet for the meeting point, signs and local accounts."
};
if (_action in ["notice","post","staff","civic","agreement","audit","terms","stand"]) exitWith {
    private _district = _districts get _id;
    private _town = (_district get "towns") getOrDefault [_townId,createHashMap];
    switch (_action) do {
        case "notice": { _town get "reason" };
        case "post": { _district get "reason" };
        case "staff": {
            private _stance = _town get "stance";
            if (({_x >= 1} count _stance) < 2 || {count (_town get "endorsed") < 2}) exitWith {
                "The civic council is still hearing objections. Complete the local recovery job."
            };
            private _old = +(_teams get _team);
            if (_old # 2 != "") exitWith {"That team is committed. Check its dispatch before assigning the civic desk."};
            if (_old # 0 != "") then {
                private _previous = (((_districts get (_old # 0)) get "towns") get (_old # 1));
                _previous set ["status","disputed"];
                _previous set ["grace",(_campaign get "review") + 2];
                _previous set ["reason",_team + " has moved. The uncovered charter has one grace review."];
                [_old # 0,_old # 1,"staffed","disputed",_team + " moved"] call AFW_fnc_campaignLog;
            };
            _teams set [_team,[_id,_townId,""]];
            _town set ["status","staffed"];
            _town set ["grace",-1];
            _town set ["service","civic desk"];
            _town set ["reason",_team + " accepted the invitation and is staffing the civic desk."];
            [_id,_townId,_old,[_id,_townId,""],_team] call AFW_fnc_campaignLog;
            _town get "reason"
        };
        case "civic": {
            private _renew = _town get "status" in ["disputed","suspended"];
            ["civic",_id,_townId,_renew] call AFW_fnc_campaignBegin;
            "Collect the marked delivery at the civic desk. The town needs a renewed service appointment."
        };
        case "agreement": {
            ["civic",_id,_townId,false,true] call AFW_fnc_campaignBegin;
            "The town has received supplies. Sign a separate public service agreement at its civic desk."
        };
        case "audit": {
            [_id,"",_id + "-civic-audit","",[0,0,0],"Public accounts confirm which civic desks are open."] call AFW_fnc_campaignCommit;
            _district get "reason"
        };
        case "terms": {
            _district set ["terms",true];
            [_id,"",_id + "-exit-terms","",[0,0,0],"The local council signed terms covering safe passage and a civic successor."] call AFW_fnc_campaignCommit;
            _district get "reason"
        };
        default {
            private _post = _district get "post";
            private _free = (keys _post) select {private _entry = _post get _x; _entry # 0 == "fit" && {_entry # 2 in ["","post"]}};
            _free sort true;
            if (_free isEqualTo []) exitWith {"The post has no free personnel eligible to stand down."};
            {
                _post set [_x,["stood down",0,""]];
                [_id,_x,"fit","stood down","accepted local safe passage"] call AFW_fnc_campaignLog;
            } forEach (_free select [0,3]);
            _district set ["stoodDown",true];
            [_id,"",_id + "-stand-down","",[0,0,0],"The post released a limited detail under the council's safe-passage offer."] call AFW_fnc_campaignCommit;
            _district get "reason"
        };
    }
};

switch (_action) do {
    case "practice": { call AFW_fnc_campaignPractice };
    case "lastShift": {
        _campaign set ["practice",true];
        private _eastPost = _districts get _east;
        _eastPost set ["negotiated",1];
        private _town = (_eastPost get "towns") get _eastTown;
        _town set ["stance",[1,2,1]]; _town set ["endorsed",["local services","public agreement"]];
        _town set ["status","staffed"]; _town set ["grace",-1];
        _teams set ["Island Civic Volunteers",[_east,_eastTown,""]];
        private _post = _eastPost get "post";
        private _members = keys _post; _members sort true;
        {(_post get _x) set [0,"stood down"]} forEach (_members select [0,6]);
        _eastPost set ["terms",true];
        ["depot",_east,_eastTown] call AFW_fnc_campaignBegin;
        "Alain Varo: Meet us at Ouméré roadside shelter. Mina can reopen the pump if you can keep us at the depot. The eastern council is ready to take the post."
    };
    case "islandPractice": { call AFW_fnc_islandPractice };
    case "recruit": {
        if (!("island-volunteers" in (AFW_state get "ledger")) &&
            {["island-volunteers",-35,localize "STR_AFW_R06_RECRUIT_REASON"] call AFW_fnc_postCredits}) then {
            _teams set ["Island Civic Volunteers",["","",""]];
            ["region","Island Civic Volunteers","local partner","available","clinic and depot volunteers joined"] call AFW_fnc_campaignLog;
            localize "STR_AFW_R06_RECRUIT_DONE"
        } else {localize "STR_AFW_R06_RECRUIT_WAIT"}
    };
    case "depot";
    case "depotField": {
        if (_action == "depotField") then { [[_actor]] call AFW_fnc_depotWorld };
        private _lead = AFW_campaignObjects getOrDefault [_east + "-depot-delegate-1",objNull];
        if (_action == "depotField" && {!alive _lead || {_lead distance2D _actor > 12}}) exitWith {"Meet Alain Varo beside the workers at the roadside shelter."};
        ["depot",_east,_eastTown] call AFW_fnc_campaignBegin;
        "Lantern Liaison: The clinic has hired you to escort Alain Varo and Mina Ratu from Ouméré roadside shelter. Speak to Alain to choose your approach."
    };
    case "readAssembly": { (_campaign get "assembly") getOrDefault ["note",localize "STR_AFW_R06_ASSEMBLY_NEED_BACKERS"] };
    case "council": {
        ["council",_north,_northTown] call AFW_fnc_campaignBegin;
        localize "STR_AFW_R06_COUNCIL_FIRST"
    };
    case "recovery": {
        ["recovery",_south,_southTown] call AFW_fnc_campaignBegin;
        localize "STR_AFW_R06_LAMI_FIRST"
    };
    case "assist": {
        private _assignment = _teams get _id;
        if (_assignment # 2 != "") exitWith {"That team already has an assignment."};
        _assignment set [2,_activeId];
        _active set ["team",_id];
        [_active get "district",_id,"available or home desk",_activeId,format ["home %1/%2",_assignment # 0,_assignment # 1]] call AFW_fnc_campaignLog;
        format ["%1 is assigned to Lami until debrief. %2",_id,
            ["Their usual desk is uncovered.","They had no home desk assignment."] select (_assignment # 0 == "")]
    };
    case "lead": {
        _active set ["lead",true];
        localize "STR_AFW_R06_LAMI_LEAD"
    };
    case "search": { [_active,"quiet"] call AFW_fnc_campaignField };
    case "inspection": { [_active,"armed"] call AFW_fnc_campaignField };
    case "fight": { [_active,"armed"] call AFW_fnc_campaignField };
    case "hear": {
        if (_isDepot) exitWith {[_active,"quiet"] call AFW_fnc_campaignField};
        private _town = (((_districts get _north) get "towns") get _northTown);
        if (AFW_state get "yardOwner" != "coalition" && {_town get "service" != "civic supply appointment"}) exitWith {
            "The delegates want a neutral service appointment before a public hearing. Deliver civic supplies to Nasua or take the advertised defence."
        };
        [_active,"quiet"] call AFW_fnc_campaignField
    };
    case "postpone": { ["postponed",localize (["STR_AFW_R06_COUNCIL_POSTPONED","STR_AFW_R06_DEPOT_POSTPONED"] select _isDepot)] call AFW_fnc_campaignFinish };
    case "sign": {
        private _delegates = [_active,"civil"] call AFW_fnc_campaignLiving;
        if (count (_delegates select {_x distance2D (_active get "position") < 32}) < 2 ||
            {!(_active getOrDefault ["safe",false])}) exitWith {
            if (_isDepot) then {"Both workers must be at the depot and the attack must have ended. Take them to the shelter if you lose the depot."} else {
                "Both delegates must be at the hall and the attack must have ended. Take them to the refuge if you lose the hall."
            }
        };
        ["signed",localize (["STR_AFW_R06_COUNCIL_SIGNED","STR_AFW_R06_DEPOT_SIGNED"] select _isDepot)] call AFW_fnc_campaignFinish
    };
    case "guideDepot": {
        private _crew = [_active,"civil"] call AFW_fnc_campaignLiving;
        private _index = _crew findIf {_x distance2D _actor < 11 && {
            (AFW_campaignOrders getOrDefault [_x getVariable ["AFW_campaignActor",""],[[],0,false]]) # 1 >= 18
        }};
        if (_index < 0 || {([_active,"enemy"] call AFW_fnc_campaignLiving) findIf {_x distance2D _actor < 27} >= 0}) exitWith {
            "Get next to the blocked worker on a clear roadside after contact has moved away."
        };
        private _spot = (getPosATL _actor) findEmptyPosition [1,4,"C_Man_casual_2_F_tanoan"];
        if (_spot isEqualTo [] || {surfaceIsWater _spot}) exitWith {"Stand on a safe section of the roadside beside the worker."};
        private _worker = _crew # _index;
        if (!local _worker) exitWith {"Wait beside the crew while they regroup."};
        _worker setPosATL _spot;
        AFW_campaignOrders deleteAt (_worker getVariable "AFW_campaignActor");
        [_active get "district",_activeId,"blocked","guided",_spot] call AFW_fnc_campaignLog;
        "The worker is back on clear ground. Stay with the crew as they continue."
    };
    case "escort": {
        _active set ["stage","evacuating"];
        _active set ["ticks",0];
        [_active get "district",_activeId,"field","evacuating",format ["field team chose the shelter at %1",(_active get "rally")]] call AFW_fnc_campaignLog;
        if (_isDepot) then {"Walk with the workers to Ouméré roadside shelter. Lantern Liaison will log their arrival."} else {localize "STR_AFW_R06_DELEGATE_NEXT"}
    };
    case "account": {
        if (([_active,"civil"] call AFW_fnc_campaignLiving) findIf {_x distance2D _actor < 32} < 0) exitWith {"At least one delegate still needs to reach the refuge."};
        ["evacuated",localize (["STR_AFW_R06_COUNCIL_SAVED","STR_AFW_R06_DEPOT_SAVED"] select _isDepot)] call AFW_fnc_campaignFinish
    };
    case "registration": {
        private _vehicle = AFW_campaignObjects getOrDefault [_activeId + "-vehicle",objNull];
        if (!alive _vehicle) exitWith {"The offroad is gone. You can still recover the crew."};
        _active set ["vehicleProof",true];
        "You have the plate and serial. Take them to Mere at the civic desk for the release papers."
    };
    case "papers": {
        _active set ["releasePapers",true];
        "Mere confirmed the vehicle belongs to the co-op. You can release it when the lane is safe."
    };
    case "crew";
    case "crewVehicle": {
        if (([_active,"civil"] call AFW_fnc_campaignLiving) findIf {_x distance2D _actor < 28} < 0) exitWith {"Find the missing crew before signing their return."};
        if (_action == "crewVehicle") then {
            private _vehicle = AFW_campaignObjects getOrDefault [_activeId + "-vehicle",objNull];
            if (!alive _vehicle || {!canMove _vehicle} || {!(_active getOrDefault ["safe",false])} ||
                {!(_active get "teamReady") && {!(_active getOrDefault ["releasePapers",false])}}) exitWith {
                "The offroad still needs a safe release and a working vehicle. You can bring the people home separately."
            };
            ["crew and vehicle",localize "STR_AFW_R06_LAMI_DONE"] call AFW_fnc_campaignFinish
        } else {
            ["crew only",localize "STR_AFW_R06_LAMI_CREW_DONE"] call AFW_fnc_campaignFinish
        }
    };
    case "deliver": {
        if (_active get "agreement") then {
            ["signed","Civic representatives signed a public service agreement after the supplies arrived."] call AFW_fnc_campaignFinish
        } else {
            ["delivered","A civic liaison received the supplies and took responsibility for the next appointment."] call AFW_fnc_campaignFinish
        }
    };
    default {""};
}
