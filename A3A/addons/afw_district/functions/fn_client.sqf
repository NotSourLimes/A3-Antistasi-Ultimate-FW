if (!hasInterface) exitWith {};

[] spawn {
    waitUntil {
        sleep 1;
        !isNull player && {
            (missionNamespace getVariable ["AFW_startError", ""]) != "" ||
            {missionNamespace getVariable ["serverInitDone", false] && {!isNil "AFW_DistrictPilot"}}
        }
    };
    private _error = missionNamespace getVariable ["AFW_startError", ""];
    if (_error != "") exitWith { systemChat _error; hint _error; };
    if (!AFW_DistrictPilot) exitWith {};
    waitUntil { sleep 0.25; !isNil "AFW_board" && {!isNil "mapX"} };

    waitUntil {sleep 0.1; !isNil "AFW_fieldIssue"};
    private _kit = AFW_fieldIssue # 0;
    private _required = [["CfgVehicles",AFW_fieldIssue # 3],["CfgWeapons",AFW_fieldIssue # 2],["CfgVehicles",_kit # 6],["CfgMagazines",_kit # 1],["CfgMagazines",AFW_fieldIssue # 1 # 1],["CfgWeapons",AFW_fieldIssue # 1 # 0],["CfgGlasses",AFW_fieldIssue # 4]];
    {_required pushBack ["CfgWeapons",_kit # _x]} forEach [0,2,3,4,5];
    private _missing = _required select {_x # 1 != "" && {!isClass (configFile >> (_x # 0) >> (_x # 1))}};
    if (_missing isNotEqualTo []) exitWith {
        diag_log format ["[AFW R10] Client missing server field issue %1",_missing];
        endLoadingScreen;
        ["AFW_PresetMismatch",false] call BIS_fnc_endMission;
    };
    systemChat localize "STR_AFW_R09_TITLE";
    systemChat localize "STR_AFW_R09_WELCOME";
    uiNamespace setVariable ["AFW_deskRead", 0];
    uiNamespace setVariable ["AFW_hudDeltaUntil", 0];
    uiNamespace setVariable ["AFW_hudTxn", nil];
    private _send = {
        params ["_target", "_caller", "_actionId", "_arguments"];
        _arguments params ["_operation", "_id"];
        if (isServer && {_caller == player} && {local _caller}) then {
            isNil { [_caller, _operation, _id, clientOwner,_target] call AFW_fnc_applyRequest };
        } else {
            [_caller, _operation, _id,_target] remoteExecCall ["AFW_fnc_request", 2];
        };
    };
    [_send] spawn AFW_fnc_campaignClient;
    private _localProfile = [worldName] call AFW_fnc_terrainProfile;
    private _town = _localProfile get "enquiryName";
    private _workshop = _localProfile get "workshopName";
    {
        _x addAction ["PMC supplier & field issue",{["supplier"] call AFW_fnc_opsMenu},[],4,true,true,"","alive _this && {isNull objectParent _this}",7];
    } forEach ([mapX,flagX,boxX,vehicleBox] arrayIntersect [mapX,flagX,boxX,vehicleBox]);
    mapX addAction ["Field contracts",{["operations"] call AFW_fnc_opsMenu},[],3.9,true,true,"",
        "alive _this && {isNull objectParent _this}",7];

    private _lastReports = -1;
    private _lastDesk = "";
    private _localPlayer = objNull;
    private _actionIds = [];
    private _lastRevision = -1;
    private _markers = [];
    private _lastReceipts = [];
    private _lastJob = "";
    private _lastDuty = "";
    private _liaisonCount = 0;
    private _dispatchReady = false;
    private _lastNasuaCue = "";
    private _lastRepairReason = "";
    private _makeMarker = {
        params ["_key", "_position", "_label", "_type", "_size", ["_color", "ColorIndependent"]];
        private _marker = createMarkerLocal ["AFW_" + _key, _position];
        _marker setMarkerColorLocal _color;
        _marker setMarkerTextLocal _label;
        if (_size > 0) then {
            _marker setMarkerShapeLocal "ELLIPSE";
            _marker setMarkerBrushLocal "Border";
            _marker setMarkerSizeLocal [_size, _size];
        } else {
            _marker setMarkerTypeLocal _type;
        };
        _markers pushBack _marker;
    };
    while {true} do {
        if (!isNull player && {player != _localPlayer}) then {
            if (!isNull _localPlayer) then { { _localPlayer removeAction _x } forEach _actionIds };
            _localPlayer = player;
            _actionIds = [
                player addAction [localize "STR_AFW_R06_TABLET_OPEN", _send, ["inbox", "momea"], 0, false, true, "",
                    "alive _this && {side group _this == teamPlayer}"],
                player addAction ["Evacuate the mechanics (give up the yard)", _send, ["evacuate", "nasua"], 3, true, true, "",
                    "alive _this && {isNull objectParent _this} && {((AFW_board # 1) get 'nasua') == 'contact'} && {_this distance2D ((AFW_board # 1) get 'yard') < 45}"],
                player addAction ["Escort workers to shelter (give up the depot)", _send, ["escort", "strategy"], 3, false, true, "",
                    "alive _this && {isNull objectParent _this} && {private _yard = (AFW_board # 1) get 'depotUrgent'; _yard isNotEqualTo [] && {_this distance2D _yard < 125}}"]
            ];
        };

        AFW_board params ["_revision", "_view"];
        {
            if (!isNull _x && {!(_x getVariable ["AFW_escortAction",false])}) then {
                _x setVariable ["AFW_escortAction",true];
                _x addAction [format ["%1: Help me walk to Ema's desk",name _x],_send,["watchHelp","freeField"],4,true,true,"","alive _this && {isNull objectParent _this} && {_target in ((AFW_board # 1) getOrDefault ['watchWounded',[]])}",6];
            };
        } forEach (_view getOrDefault ["watchWounded",[]]);
        private _book=_view getOrDefault ["turningBook",objNull];
        if (!isNull _book && {!(_book getVariable ["AFW_logAction",false])}) then {
            _book setVariable ["AFW_logAction",true];
            _book addAction ["Read LR 17's turning duty book",_send,["turningLog","freeField"],2,false,true,"","alive _this && {_target==((AFW_board # 1) getOrDefault ['turningBook',objNull])}",5];
        };
        {
            private _target=_x;
            if (isNull _target || {_target getVariable ["AFW_collectionActions",false]}) then {continue};
            private _role=_target getVariable ["AFW_collectionRole",""];
            if (_role=="book") then {
                _target addAction ["Read the turning receiving book",_send,["postBook","freeField"],2,false,true,"","alive _this && {isNull objectParent _this}",6];
            };
            if (_role=="clerk") then {
                _target addAction ["Sign the Watch casualty in with Ema",_send,["watchReceive","freeField"],4,true,true,"","alive _this && {((AFW_board # 1) getOrDefault ['watchEscort',''])=='walking'}",6];
                _target addAction ["Ask Ema about the road",_send,["askRoad-NAS","freeField"],3,true,true,"","alive _target && {isNull objectParent _this} && {(((AFW_board # 1) get 'overdue') # 8)}",6];
                _target addAction ["Ask Ema who came back",_send,["watchBook","freeField"],1,false,true,"","alive _this",6];
            };
            private _actions=switch (_role) do {
                case "clerk": {[["Ask Ema about Miri","ask",["clerk"]],["Ask Ema who returned","read",["closed"]]]};
                case "resident": {[["Ask Niko about NAS 14","ask",["witness"]]]};
                case "mechanic": {[["Check in with Miri","checkMiri",["search"]],["Walk Miri back to Nasua","walk",["search","drive"]],["Bring Miri home in NAS 14","drive",["search","walk"]],["Speak to Miri Varo","read",["closed","recovery"]],["Hand workshop spares to Miri","spares",["closed","recovery"]]]};
                case "book": {[["Read the signed collection book","book",["clerk","witness"]],["Read the workshop return entry","read",["offered","closed","delegated","recovery"]],["Claim the workshop refill","fuel",["closed"]]]};
                default {[]};
            };
            {
                _x params ["_label","_code","_stages"];
                private _condition=format ["alive _target && {isNull objectParent _this} && {(((AFW_board # 1) get 'overdue') # 0) in %1}",_stages];
                if (_role=="clerk" && {_code=="ask"}) then {_condition=_condition+" && {(((AFW_board # 1) get 'overdue') # 8)}"};
                if (_code=="spares") then {
                    _condition=_condition+" && {((((AFW_board # 1) get 'overdue') # 7) # 0)} && {(((AFW_board # 1) get 'priorities') param [1,''])=='yard'} && {(((AFW_board # 1) get 'priorities') param [2,''])=='carry'}";
                };
                if (_code=="fuel") then {_condition=_condition+" && {((AFW_board # 1) get 'overdue') # 6}"};
                _target addAction [_label,_send,[_code,"overdue"],4,true,true,"",_condition,6];
            } forEach _actions;
            _target setVariable ["AFW_collectionActions",true];
        } forEach (missionNamespace getVariable ["AFW_overdueTargets",[]]);
        if (markerShape "AFW_collectionDesk"=="" && {"overdue" in _view}) then {
            createMarkerLocal ["AFW_collectionDesk",(_view get "overdue") # 4];
            "AFW_collectionDesk" setMarkerTypeLocal "loc_Tourism";
            "AFW_collectionDesk" setMarkerTextLocal "Nasua workshop · collection book";
        };
        {
            private _target=_x;
            if (!isNull _target && {!(_target getVariable ["AFW_localFreightAction",false])}) then {
                private _role=_target getVariable ["AFW_freightRole",[]];
                if (count _role==2) then {
                    _role params ["_verb","_field"];
                    private _label=if (_verb=="collect") then {["Collect workshop spares","Collect clinic fuel"] select (_field=="clinic")} else {["Hand over workshop spares","Hand over clinic fuel"] select (_field=="clinic")};
                    _target addAction [_label,_send,[_verb,"priorities"],4,true,true,"",
                        "[_target,_this] call AFW_fnc_freightAction",4];
                    _target setVariable ["AFW_localFreightAction",true];
                };
            };
        } forEach (missionNamespace getVariable ["AFW_freightTargets",[]]);
        if (!isNull player && {player distance2D (_view get "momeaWork") < 135}) then {
            private _roles = _localProfile get "streetRoles";
            {
                private _resident = _x;
                private _id = _resident getVariable ["AFW_actorId", ""];
                private _index = _roles findIf {_x # 0 == _id};
                if (_index >= 0 && {!(_resident getVariable ["AFW_localStreetAction", false])}) then {
                    _resident setVariable ["AFW_localStreetAction", true];
                    private _names = ["Speak to Mika Nali", localize "STR_AFW_R06_MOMEA_LINA", localize "STR_AFW_R06_MOMEA_TOMA"];
                    private _operations = ["mika","clinic","shop"];
                    _resident addAction [_names # _index, _send, [_operations # _index,"street"], 3, true, true, "",
                        "alive _target && {alive _this}", 8];
                };
            } forEach (nearestObjects [player, ["Man"], 90]);
        };
        if (_revision > _lastRevision) then {
            private _job = _view get "active";
            private _nasuaPhase = _view get "nasua";
            private _nasuaResult = (_view get "nasuaReceipt") param [1, ""];
            private _yardReady = (_view get "secure") && {(_view get "repairTime") >= 75};
            private _nasuaCue = "";
            private _repairReason = _view get "repairState";
            if (_nasuaPhase == "contact" && {_repairReason != _lastRepairReason}) then {
                if (_repairReason == "crew lost") then {systemChat "The mechanics are lost. Use Call off the Nasua defence."};
                if (_repairReason == "truck lost") then {systemChat "The offroad is destroyed. Evacuate any surviving mechanics or call off the defence."};
            };
            _lastRepairReason = _repairReason;
            if (_nasuaPhase == "contact" && {_yardReady}) then {
                _nasuaCue = format ["%1 is ready. In the yard, use Sign off the secured yard.", _workshop];
            };
            if (_nasuaPhase == "evacuating" && {_view get "crewAtRefuge" > 0}) then {
                _nasuaCue = "A mechanic reached the refuge. Follow the map marker and use Confirm the crew rescue.";
            };
            if (_nasuaResult in ["held", "rescued"]) then {
                _nasuaCue = [
                    format ["%1 held. Return to HQ, then use Tab > Game Options > Persistent Save. The workshop and its offroad are marked on your map.", _workshop],
                    format ["Crew rescued, yard conceded. Return to HQ, then use Tab > Game Options > Persistent Save. The survivors are marked at the refuge.", _workshop]
                ] select (_nasuaResult == "rescued");
            };
            if (_nasuaCue != _lastNasuaCue && {_nasuaCue != ""}) then { systemChat _nasuaCue };
            _lastNasuaCue = _nasuaCue;
            if (_view get "dispatchReady" && {!_dispatchReady}) then {
                systemChat "The station dispatch summary is available. Use Open field tablet in the action menu.";
            };
            _dispatchReady = _view get "dispatchReady";
            if (_view get "liaisonCount" > _liaisonCount) then {
                systemChat "New update filed. Use Open field tablet in the action menu.";
            };
            _liaisonCount = _view get "liaisonCount";
            private _reportCount=count (_view get "fieldReports");
            if (_lastReports>=0 && {_reportCount>_lastReports}) then {systemChat "New field entry. Open field tablet for its source, time and grid."};
            _lastReports=_reportCount;
            private _collection=_view get "overdue";
            if (_collection # 0 in ["clerk","witness","walk","drive"] && {_collection # 9!=_lastDesk}) then {systemChat (_collection # 9)};
            _lastDesk=_collection # 9;
            private _duty = _view get "duty";
            if (_duty == "attending" && {_duty != _lastDuty} && {_job == "momea"} && {_view get "momea" == "enquiry"}) then {
                systemChat "The duty crew arrived. Approach the investigator on foot and use Show work order to the duty officer.";
            };
            _lastDuty = _duty;
            if (_job != _lastJob) then {
                _lastJob = _job;
                if (_job == "momea") then {
                    systemChat format ["%1 enquiry: walk to the marked work-order drop where the resident can see you. The field tablet is in your action menu.", _town];
                };
                if (_job == "nasua") then {
                    systemChat format ["%1 defence: protect the mechanics until the offroad is repaired. Secure the yard or lead the crew to the refuge.", _workshop];
                };
            };
            if (_lastRevision >= 0) then {
                {
                    private _receipt = _view get _x;
                    if (_receipt isNotEqualTo [] && {!((_receipt # 0) in _lastReceipts)}) then {
                        systemChat format ["%1 | %2 | %3 credits. %4", _receipt # 0, _receipt # 1, _receipt # 2, _receipt # 3];
                    };
                } forEach ["momeaReceipt", "nasuaReceipt"];
            };
            _lastReceipts = ["momeaReceipt", "nasuaReceipt"] apply { (_view get _x) param [0, ""] };
            _lastRevision = _revision;
            { deleteMarkerLocal _x } forEach _markers;
            _markers = [];
            if ((_view get "districtDesk") isNotEqualTo []) then {
                ["districtDesk", _view get "districtDesk", "Coalition district desk", "mil_dot", 0] call _makeMarker;
            };
            if ((_view get "delivery") isNotEqualTo []) then {
                ["delivery", _view get "delivery", format ["PMC offroad | %1", _view get "transportStatus"], "mil_dot", 0] call _makeMarker;
            };
            if ((_view get "recovery") isNotEqualTo []) then {
                ["supply", _view get "recovery", "Coalition supply cache | Recover for 30 credits", "mil_dot", 0] call _makeMarker;
            };
            {
                if (count _x==5 && {_x # 0=="PMC map note"}) then {
                    ["hypothesis"+str _forEachIndex,_x # 4,"PMC hypothesis · possible destination","mil_unknown",0] call _makeMarker;
                };
            } forEach (_view getOrDefault ["fieldReports",[]]);
            private _fieldRoute = _view get "fieldRoute";
            if (!isNull mapX) then { ["fieldHQ", getPosATL mapX, "Field HQ", "mil_flag", 0] call _makeMarker };
            if ((_fieldRoute # 0) isNotEqualTo []) then {
                ["fieldGoal", _fieldRoute # 0, _fieldRoute # 2, "mil_objective", 0] call _makeMarker;
                if ((_fieldRoute # 1) distance2D (_fieldRoute # 0) > 24) then {
                    ["fieldApproach", _fieldRoute # 1, "Approach to " + (_fieldRoute # 2), "mil_dot", 0] call _makeMarker;
                };
            };
            private _pickup = _view get "supplierBay";
            if (_pickup isNotEqualTo [] && {_view get "transportPayment" > 0}) then {
                ["pickupReference",_pickup,localize "STR_AFW_R06_PICKUP_REFERENCE","mil_dot",0] call _makeMarker;
            };
            private _streetSites = _view get "streetSites";
            if (_streetSites isNotEqualTo []) then {
                private _status = _view get "streetStatus";
                private _late = _view get "streetLate";
                ["streetClinic", (_streetSites # 1) # ([1,2] select _late), "Lina Varo | Clinic caretaker", "mil_dot", 0] call _makeMarker;
                ["streetShop", (_streetSites # 2) # ([1,2] select _late),
                    if (_status == "opened") then {"Toma Ratu | Evening counter open"} else {"Toma Ratu | Evening counter closed"}, "mil_dot", 0] call _makeMarker;
            };
            if (_view get "momea" != "offered") then {
                private _label = format ["%1 duty: %2", _view get "stationName", _view get "duty"];
                if (_view get "resumeMomea") then { _label = format ["%1 duty | Approach to resume", _view get "stationName"] };
                ["station", _view get "station", _label, "mil_dot", 0] call _makeMarker;
                if (_view get "momea" == "observe") then {
                    ["work", _view get "momeaWork", format ["%1 work-order drop", _town], "mil_dot", 0] call _makeMarker;
                    ["workArea", _view get "momeaWork", "", "", 4] call _makeMarker;
                } else {
                    ["enquiry", _view get "momeaArea", format ["%1 duty crew approach", _town], "mil_dot", 0] call _makeMarker;
                };
                if (_view get "report" isNotEqualTo []) then {
                    ["report", _view get "report", "Reported area", "", 50] call _makeMarker;
                };
            };
            if (_nasuaPhase != "offered") then {
                private _label = format ["%1 yard | Approach to start the defence", _workshop];
                private _color = "ColorIndependent";
                if (_nasuaPhase == "contact") then {
                    _label = format ["%1 yard | %2", _workshop, [_view] call AFW_fnc_repairText];
                    if (_yardReady) then { _label = format ["%1 yard | Ready to sign off", _workshop] };
                };
                if (_nasuaPhase == "evacuating") then {
                    _label = format ["%1 yard | Conceded during evacuation", _workshop];
                    _color = "ColorRed";
                };
                if (_nasuaPhase == "resolved") then {
                    _label = format ["%1 yard | %2", _workshop, _view get "yardOwner"];
                    if (_view get "yardOwner" == "occupation") then { _color = "ColorRed" };
                    if (_nasuaResult == "held") then {
                        _label = format ["%1 workshop open | Offroad %2", _workshop, _view get "truck"];
                    };
                    if (_nasuaResult == "rescued") then {
                        _label = format ["%1 workshop lost | %2", _workshop, _view get "yardOwner"];
                    };
                };
                if (_view get "resumeNasua") then { _label = format ["%1 yard | Approach to resume", _workshop] };
                ["yard", _view get "yard", _label, "mil_circle", 0, _color] call _makeMarker;
                if (_nasuaPhase == "evacuating") then {
                    private _refugeLabel = format ["Mechanics' refuge | %1 arrived | %2 s left", _view get "crewAtRefuge", _view get "evacRemaining"];
                    ["refuge", _view get "refuge", _refugeLabel, "mil_dot", 0] call _makeMarker;
                };
                if (_nasuaResult == "rescued") then {
                    private _refugeLabel = "Mechanics' refuge";
                    if (_view get "rescuedCrew" isNotEqualTo []) then {
                        _refugeLabel = format ["Mechanics' refuge | Evacuated: %1", (_view get "rescuedCrew") joinString ", "];
                    };
                    ["refuge", _view get "refuge", _refugeLabel, "mil_dot", 0] call _makeMarker;
                };
            };
        };
        // A host can cease to be alone while a native display stays open.
        if (!isNull (findDisplay 77211)) then {
            ((findDisplay 77211) displayCtrl 1714) ctrlShow (call AFW_fnc_soloTools);
            if ((uiNamespace getVariable ["AFW_opsMode",""])=="solo" && {!(call AFW_fnc_soloTools)}) then {["operations"] call AFW_fnc_opsMenu};
        };
        if (!isNull (findDisplay 77210)) then {((findDisplay 77210) displayCtrl 77412) ctrlShow (call AFW_fnc_soloTools)};
        call AFW_fnc_hud;
        sleep 1;
    };
};
