// The transport records the sender. Every transaction rechecks the requester.
if (!isServer || {isNil "AFW_state"} || {isRemoteExecuted} ||
    {!(missionNamespace getVariable ["serverInitDone", false])}) exitWith {};
params ["_actor", "_operation", "_id", "_sender",["_target",objNull]];
private _listenHost = hasInterface && {_actor == player} && {local _actor};
if (_sender <= 0 || {isNull _actor} || {_sender != owner _actor} || {!isPlayer _actor} ||
    {!_listenHost && {getPlayerUID _actor == ""}} || {side group _actor != teamPlayer} || {!alive _actor} ||
    {lifeState _actor == "INCAPACITATED"} || {_actor getVariable ["incapacitated", false]} ||
    {_actor getVariable ["ACE_isUnconscious", false]}) exitWith {};

if (_id == "sponsor" && {_operation == "respawn"}) exitWith {
    if (_actor getVariable ["AFW_initialKitSent",false] || {primaryWeapon _actor != ""}) exitWith {};
    _actor setVariable ["AFW_initialKitSent",true];
    if (_listenHost) then {[_actor,"respawn"] call AFW_fnc_issueKit}
    else {[_actor,"respawn"] remoteExecCall ["AFW_fnc_issueKit",_actor]};
};
if (_id == "overdue") exitWith {
    private _reply=[_operation,_actor,_target] call AFW_fnc_overdueRequest;
    if (_reply!="") then {_reply remoteExecCall ["systemChat",_sender]};
    call AFW_fnc_publish;
};
if (_id=="freeField") exitWith {
    private _reply=[_operation,_actor,_target] call AFW_fnc_fieldActions;
    if (_reply!="") then {_reply remoteExecCall ["systemChat",_sender]};call AFW_fnc_publish;
};
if (_id == "roadDuty") exitWith {
    private _reply=[_operation,_actor] call AFW_fnc_roadRequest;
    if (_reply!="") then {_reply remoteExecCall ["systemChat",_sender]};
    call AFW_fnc_publish;
};
if (_id == "priorities") exitWith {
    private _solo=_listenHost && {missionNamespace getVariable ["AFW_SoloTest",false]} && {count (allPlayers - entities "HeadlessClient_F")==1};
    if (_operation in ["collect","deliver"] && {!([_target,_actor,_operation] call AFW_fnc_freightAction)}) exitWith {};
    private _reply=[_operation,_actor,_solo] call AFW_fnc_priorityRequest;
    if (_reply!="") then {_reply remoteExecCall ["systemChat",_sender]};
    call AFW_fnc_orders;
    call AFW_fnc_publish;
};
if (_id == "service") exitWith {
    private _reply=[_actor,_operation] call AFW_fnc_serviceRequest;
    _reply remoteExecCall ["systemChat",_sender];
    call AFW_fnc_publish;
};
if (_id == "fieldRoute") exitWith {
    if !(_operation in ["hq","onward","serviceRoad"]) exitWith {};
    private _solo = _listenHost && {missionNamespace getVariable ["AFW_SoloTest",false]} &&
        {count (allPlayers - entities "HeadlessClient_F") == 1};
    ([_actor,_operation,_solo] call AFW_fnc_travelField) remoteExecCall ["systemChat",_sender];
};
if (_id == "strategy") exitWith {
    private _solo = _listenHost && {missionNamespace getVariable ["AFW_SoloTest",false]} &&
        {count (allPlayers - entities "HeadlessClient_F") == 1};
    private _reply = [_actor,_operation,_solo] call AFW_fnc_campaignRequest;
    if (_reply != "") then { _reply remoteExecCall ["systemChat",_sender] };
    call AFW_fnc_publish;
};
if (_id == "street") exitWith {
    private _reply = [_operation, _actor] call AFW_fnc_streetTalk;
    if (_reply != "") then { _reply remoteExecCall ["systemChat", _sender] };
    call AFW_fnc_publish;
};
if (_id == "hq") exitWith {
    if (_operation == "supplierVisit") exitWith {
        if (!_listenHost || {!(missionNamespace getVariable ["AFW_SoloTest",false])} ||
            {count (allPlayers - entities "HeadlessClient_F") != 1} || {!isNull objectParent _actor}) exitWith {};
        private _bay = AFW_state get "supplierBay";
        if (_bay isEqualTo []) exitWith {};
        if (_actor distance mapX <= 7 && {AFW_state get "transportDelivered"} && {!(AFW_state get "transportCollected")}) then {
            private _drop = _bay findEmptyPosition [5, 19, typeOf _actor];
            if (_drop isNotEqualTo [] && {!surfaceIsWater _drop}) then {
                _actor setPosATL _drop;
                _actor setDir (_drop getDir _bay);
                systemChat (localize "STR_AFW_R06_PICKUP_ARRIVED");
            };
        };
    };
    if (_operation == "districtTalk") exitWith {
        private _near = (AFW_profile get "liaisonIds") findIf {
            private _liaison = AFW_objects getOrDefault [_x, objNull];
            alive _liaison && {_actor distance _liaison <= 10}
        };
        if (_near >= 0) then {
            private _notice = (AFW_state get "districtTurn") # 3;
            _notice remoteExecCall ["systemChat", _sender];
        };
    };
    if (_operation == "recovery") exitWith {
        private _site = AFW_state get "recoveryPoint";
        if (_site isNotEqualTo [] && {_actor distance2D _site < 8} && {isNull objectParent _actor}) then {
            private _reply = [_operation] call AFW_fnc_supply;
            _reply remoteExecCall ["systemChat", _sender];
            call AFW_fnc_publish;
        };
    };
    if (_operation=="districtVisit" && {_actor distance mapX>7}) exitWith {};
    if !([_actor] call AFW_fnc_atSupply) exitWith {"Visit the HQ flag, vehicle box, arsenal crate or map on foot." remoteExecCall ["systemChat",_sender]};
    if (_operation == "districtVisit") exitWith {
        private _site = (AFW_state get "districtTurn") param [1, []];
        if (_listenHost && {missionNamespace getVariable ["AFW_SoloTest", false]} &&
            {count (allPlayers - entities "HeadlessClient_F") == 1} && {_site isNotEqualTo []}) then {
            private _drop = _site findEmptyPosition [8, 24, typeOf _actor];
            if (_drop isEqualTo [] || {surfaceIsWater _drop}) exitWith {systemChat "No clear drop-off. Follow the Coalition district desk map marker."};
            _actor setPosATL _drop;
            _actor setDir (_drop getDir _site);
            systemChat "Coalition district desk. Approach the liaison and use Speak to district liaison.";
        };
    };
    if (_operation in ["reissue","field facewear"]) exitWith {
        private _reason = if (_operation == "reissue") then {"HQ reissue"} else {_operation};
        if (_listenHost) then {
            [_actor, _reason] call AFW_fnc_issueKit;
        } else {
            [_actor, _reason] remoteExecCall ["AFW_fnc_issueKit", _actor];
        };
    };
    private _reply = [_operation] call AFW_fnc_supply;
    if (_reply != "") then { _reply remoteExecCall ["systemChat", _sender] };
    call AFW_fnc_publish;
};
private _anchors = AFW_state get "anchors";
private _job = _id;
private _enquiryName = AFW_profile get "enquiryName";
private _workshopName = AFW_profile get "workshopName";
if !(_job in ["momea", "nasua"]) exitWith {};
private _active = AFW_state get "active";
private _phase = AFW_state get _job;
if (_operation in ["inbox","dispatchInbox"]) exitWith {
    if (_job == "momea") then {
        private _inbox = [AFW_state] call AFW_fnc_dispatchSummary;
        _inbox resize 8;
        private _notes = AFW_state get "liaison";
        private _service = AFW_profile get "serviceCaseId";
        private _current = ["opened", "deferred", "dispatch", "queued"] findIf {_service + "-" + _x in _notes};
        private _street = if (_current < 0) then {[]}
            else {[_notes get (_service + "-" + (["opened", "deferred", "dispatch", "queued"] # _current)),
                _notes get (_service + "-account")]};
        _inbox append [+(AFW_state get "districtTurn"), _street, (call AFW_fnc_campaignView) # 0,_operation=="dispatchInbox"];
        if (_listenHost) then {
            _inbox call AFW_fnc_showInbox;
        } else {
            _inbox remoteExecCall ["AFW_fnc_showInbox", _sender];
        };
    };
};
if (_job in AFW_resumePending && {!(_operation in ["accept", "travel"])}) exitWith {};
if (_operation == "refugeContact") exitWith {
    if (_job == "nasua" && {((AFW_state get "nasuaReceipt") param [1, ""]) == "rescued"}) then {
        private _contacts = (call AFW_fnc_refugeCrew) select {
            (_x getVariable ["AFW_actorId", ""]) in (AFW_state get "rescuedCrew") && {_actor distance _x <= 12}
        };
        private _reply = "Approach an evacuated mechanic at the refuge.";
        if (_contacts isNotEqualTo []) then {
            _reply = format ["%1: We're set up here for now. We can reopen the workshop if the coalition gets it back.", name (_contacts # 0)];
        };
        _reply remoteExecCall ["systemChat", _sender];
    };
};
private _soloTravel = _listenHost && {missionNamespace getVariable ["AFW_SoloTest", false]} &&
    {count (allPlayers - entities "HeadlessClient_F") == 1} && {isNull objectParent _actor};
if (_operation == "returnHQ") exitWith {
    private _nearOutcome = if (_job == "momea") then {_actor distance2D AFW_workPoint < 65} else {
        _actor distance2D (_anchors get "yard") < 195 || {_actor distance2D (_anchors get "refuge") < 65}
    };
    if (_soloTravel && {_phase == "resolved"} && {_active == ""} && {_nearOutcome}) then {
        private _drop = (getPosATL mapX) findEmptyPosition [3, 15, typeOf _actor];
        if (_drop isEqualTo [] || {surfaceIsWater _drop}) exitWith {
            systemChat "No clear HQ drop-off was found. Use the HQ marker to return by road.";
        };
        _actor setPosATL _drop;
        _actor setDir (_drop getDir mapX);
        diag_log format ["[AFW] Solo host returned from %1 to HQ.", [_enquiryName, _workshopName] select (_job == "nasua")];
        systemChat "Back at HQ. The contracts board has your next offer.";
    };
};
if (_operation in ["travel", "revisit"]) exitWith {
    private _staged = _phase in ["observe", "muster"] || {_job in AFW_resumePending};
    private _result = (AFW_state get "nasuaReceipt") param [1, ""];
    private _revisit = _operation == "revisit";
    private _canTravel = if (_revisit) then {
        _job == "nasua" && {_phase == "resolved"} && {_active == ""} && {_result in ["held", "rescued"]}
    } else {
        if (_job == "momea") then { _phase != "offered" && {_active in ["", _job]} } else { _active == _job && {_staged} }
    };
    if (_soloTravel && {_canTravel} && {_actor distance mapX <= 7}) then {
        private _rally = _anchors get "refuge";
        private _destination = _anchors get "yard";
        if (_job == "momea") then {
            _destination = AFW_workPoint;
            private _road = _anchors get "enquiryRoad";
            _rally = _road getPos [7, _destination getDir _road];
        };
        if (_revisit) then {
            if (_result == "held") then {
                _rally = _destination getPos [25, _destination getDir _rally];
            } else {
                _destination = _rally;
            };
        };
        private _position = _rally findEmptyPosition [0, 12, typeOf _actor];
        if (_position isEqualTo [] || {surfaceIsWater _position}) exitWith {
            systemChat "No clear drop-off was found. Use the contract marker to travel by road.";
        };
        _actor setPosATL _position;
        _actor setDir (_position getDir _destination);
        if (_revisit) exitWith {
            diag_log format ["[AFW] Solo host revisited %1 | %2 | yard %3 | offroad %4.",
                _workshopName, _result, AFW_state get "yardOwner", AFW_state get "truck"];
            if (_result == "rescued") then {
                systemChat format ["%1 refuge. Check on the mechanics. The field team gave up the workshop and service offroad.", _workshopName];
            } else {
                if (AFW_state get "truck" == "available") then {
                    systemChat format ["%1 workshop. The repaired service offroad is available. You can get in and drive it.", _workshopName];
                } else {
                    systemChat format ["%1 workshop. The coalition still holds the yard. The service offroad was lost.", _workshopName];
                };
            };
        };
        diag_log format ["[AFW] Solo host traveled to the %1 start at %2.", _job, _position];
        if (_job == "nasua") then {
            systemChat format ["%1 rally point. Approach the marked yard to start the defence.", _workshopName];
        } else {
            private _instruction = if (_phase == "observe") then {
                "Walk to the marked work-order drop and pause there in daylight where the resident can see you."
            } else { "Check Open field tablet and speak to the contacts marked along the street." };
            systemChat format ["%1 work area. %2", _enquiryName, _instruction];
        };
    } else {
        systemChat "Use test travel from the HQ board before contact, after restoring an active job, or to revisit a finished hold or rescue.";
    };
};
private _receipt = AFW_state get (_job + "Receipt");
private _message = "";
if (_receipt isNotEqualTo []) then {
    _message = format ["%1 | %2 | %3 credits. %4", _receipt # 0, _receipt # 1, _receipt # 2, _receipt # 3];
} else {
    if (_operation == "accept") then {
        if (_actor distance mapX <= 7 && {[_job] call AFW_fnc_acceptJob}) then {
            _message = [
                format [localize "STR_AFW_R06_YARD_ACCEPT", _workshopName, AFW_state get "alliedId"],
                localize "STR_AFW_R06_MOMEA_ACCEPT"
            ] select (_job == "momea");
        } else {
            _message = "Accept offers at the HQ board while it has no active contract.";
        };
    } else {
        if (_active != _job) exitWith {};
        if (_job == "momea") then {
            if (_operation == "explain" && {_phase == "enquiry"} && {AFW_state get "duty" == "attending"}) then {
                private _officer = AFW_objects getOrDefault [AFW_profile get "investigatorId", objNull];
                if (alive _officer && {lifeState _officer != "INCAPACITATED"} && {isNull objectParent _officer} && {_actor distance _officer <= 12}) then {
                    private _danger = AFW_state get "danger";
                    _receipt = if (_danger == "") then {
                        ["momea", "cleared", "The field team showed the work order and the officers cleared the enquiry."] call AFW_fnc_settle
                    } else {
                        ["momea", "danger", _danger] call AFW_fnc_settle
                    };
                } else {
                    _message = "Stand within 12 m of the attending officer to show the work order.";
                };
            };
        } else {
            private _yard = _anchors get "yard";
            private _distance = _actor distance2D _yard;
            if (_operation == "secure" && {_phase == "contact"} && {_distance < 28}) then {
                _receipt = [_actor] call AFW_fnc_tryHold;
                if (_receipt isEqualTo []) then {
                    _message = "Sign off after the repair is complete and the yard stays secure for 28 seconds.";
                };
            };
            if (_operation == "evacuate" && {_phase == "contact"} && {_distance < 45}) then {
                AFW_state set ["nasua", "evacuating"];
                AFW_state set ["holdTime", 0];
                diag_log format ["[AFW] %1 crew evacuation ordered. The field team conceded the yard.", _workshopName];
                _message = "Follow the mechanics to the refuge marked on your map. When one reaches it, use Confirm the crew rescue.";
            };
            if (_operation == "rescue" && {_phase == "evacuating"} && {_actor distance2D (_anchors get "refuge") < 32} &&
                {(call AFW_fnc_refugeCrew) isNotEqualTo []}) then {
                _receipt = ["nasua", "rescued", "A mechanic reached the refuge and the field team conceded the workshop."] call AFW_fnc_settle;
            };
            if (_operation == "withdraw" && {_phase in ["muster", "contact", "evacuating"]} && {_distance < 175}) then {
                if (_phase == "evacuating" && {(call AFW_fnc_refugeCrew) isNotEqualTo []}) then {
                    _receipt = ["nasua", "rescued", "The team withdrew after a mechanic reached the refuge."] call AFW_fnc_settle;
                } else {
                    _receipt = ["nasua", "withdrawn", "The field team called off the defence before securing the asset or extracting a mechanic."] call AFW_fnc_settle;
                };
            };
        };
    };
};

call AFW_fnc_orders;
call AFW_fnc_publish;
if (_message != "") then { _message remoteExecCall ["systemChat", _sender]; };
