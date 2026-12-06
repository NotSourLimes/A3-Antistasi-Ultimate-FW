// Human-readable public destination and a safe approach point. Run on the server.
private _campaign = AFW_state get "campaign";
private _op = _campaign get "active";
private _anchors = AFW_state get "anchors";
private _route = [[],[],localize "STR_AFW_R06_NO_JOB",localize "STR_AFW_R06_PICK_JOB",false];
private _roadRoute=(call AFW_fnc_roadView) param [2,[]];
if (_roadRoute isNotEqualTo []) exitWith {_roadRoute};
private _caseRoute=(call AFW_fnc_overdueView) # 1;
if (_caseRoute isNotEqualTo []) exitWith {_caseRoute};
private _legacy = AFW_state get "active";
if (_legacy == "momea") exitWith {
    private _site = AFW_workPoint;
    private _cue = if (AFW_state get "momea" == "observe") then {localize "STR_AFW_R06_MOMEA_DROP"} else {
        if (AFW_state get "duty" == "attending") then {localize "STR_AFW_R06_MOMEA_OFFICER"} else {localize "STR_AFW_R06_MOMEA_WAIT"}
    };
    [_site,_anchors get "enquiryRoad",localize "STR_AFW_R06_MOMEA_PLACE",_cue,false]
};
if (_legacy == "nasua") exitWith {
    private _phase = AFW_state get "nasua";
    private _evac = _phase == "evacuating";
    [
        _anchors get (["yard","refuge"] select _evac),_anchors get "refuge",
        localize (["STR_AFW_R06_YARD","STR_AFW_R06_YARD_REFUGE"] select _evac),
        localize (["STR_AFW_R06_YARD_NEXT","STR_AFW_R06_YARD_ESCORT"] select _evac),
        _phase in ["contact","evacuating"] && {!("nasua" in AFW_resumePending)}
    ]
};
if (count _op > 0) exitWith {
    private _kind = _op get "kind";
    private _stage = _op get "stage";
    private _district = _op get "district";
    private _profile = AFW_campaignWorld select (AFW_campaignWorld findIf {_x # 0 == _district});
    private _sites = _profile # 5;
    private _place = _op get "position";
    private _label = localize "STR_AFW_R06_CIVIC_DESK";
    private _cue = localize "STR_AFW_R06_CIVIC_NEXT";
    if (_kind == "depot") exitWith {
        private _shelter = _sites get "refuge";
        private _site = _sites get "meeting";
        private _location = [_site,_shelter] select (_stage in ["briefed","evacuating"]);
        private _label = ["Ouméré clinic depot","Ouméré roadside shelter"] select (_stage in ["briefed","evacuating"]);
        private _cue = switch (_stage) do {
            case "briefed": {"Speak to Alain Varo at the roadside shelter."};
            case "escort": {"Walk beside Alain and Mina to the clinic pump."};
            case "evacuating": {"Stay with the surviving workers until they reach the roadside shelter. The depot is being left behind."};
            default {_op getOrDefault ["workReason","Stay with Mina at the pump."]};
        };
        if (_op getOrDefault ["stalled",false]) then { _cue = "Go to the delayed worker. Choose Guide the crew to the road in Local actions." };
        [_location,_shelter,_label,_cue,_stage != "briefed" && {_op get "mode" == "armed"} && {!(_op getOrDefault ["safe",false])}]
    };
    if (_kind == "council") then {
        private _depot = _kind == "depot";
        _label = localize (["STR_AFW_R06_COUNCIL_PLACE","STR_AFW_R06_DEPOT_PLACE"] select _depot);
        _cue = switch (_stage) do {
            case "briefed": {localize (["STR_AFW_R06_COUNCIL_FIRST","STR_AFW_R06_DEPOT_FIRST"] select _depot)};
            case "evacuating": {
                _place = _sites get "refuge";
                _label = localize (["STR_AFW_R06_COUNCIL_REFUGE","STR_AFW_R06_DEPOT_REFUGE"] select _depot);
                localize "STR_AFW_R06_DELEGATE_NEXT"
            };
            default {
                if (_op getOrDefault ["safe",false]) then {
                    localize (["STR_AFW_R06_COUNCIL_SIGN","STR_AFW_R06_DEPOT_SIGN"] select _depot)
                } else {
                    if (_op get "mode" == "quiet") then {"Wait by the meeting point while the delegates check the papers."} else {
                        localize (["STR_AFW_R06_COUNCIL_NEXT","STR_AFW_R06_DEPOT_NEXT"] select _depot)
                    }
                }
            };
        };
    };
    if (_kind == "recovery") then {
        _label = localize "STR_AFW_R06_LAMI_COOP";
        _cue = localize "STR_AFW_R06_LAMI_FIRST";
        if (_stage == "field") then {
            _place = _op get "vehicleSite";
            _label = localize "STR_AFW_R06_LAMI_LANE";
            _cue = if (_op getOrDefault ["teamReady",false] || {_op getOrDefault ["releasePapers",false]}) then {
                localize "STR_AFW_R06_LAMI_READY"
            } else {
                if (_op get "team" != "") then {localize "STR_AFW_R06_LAMI_WAIT"} else {
                    if (_op getOrDefault ["vehicleProof",false]) then {
                        _place = _op get "position";
                        _label = localize "STR_AFW_R06_LAMI_COOP";
                        localize "STR_AFW_R06_LAMI_PAPERS"
                    } else {localize "STR_AFW_R06_LAMI_CHECK"}
                }
            };
        };
    };
    [_place,_op get "rally",_label,_cue,_stage in ["field","evacuating"] &&
        {_op get "mode" == "armed"} && {!(_op getOrDefault ["safe",false])}]
};
private _priority=call AFW_fnc_priorityView;
if (_priority isNotEqualTo [] && {(_priority # 3) isNotEqualTo []}) exitWith {_priority # 3};
private _assembly = _campaign getOrDefault ["assembly",createHashMap];
if (_assembly getOrDefault ["status",""] in ["called","postponed","mandate"]) then {
    private _hall = call AFW_fnc_assemblySite;
    if (!isNil "_hall" && {_hall isNotEqualTo []}) then {
        _route = [_hall,_hall,localize "STR_AFW_R06_ASSEMBLY_PLACE",
            "The registrar will record the vote. Visit the hall to read the notice, or continue your field work.",false];
    };
};
if (_assembly getOrDefault ["status",""] == "idle") then {
    private _east = AFW_campaignWorld # 2;
    private _desk = (_east # 5) get "meeting";
    private _secured = (call AFW_fnc_assemblyBackers);
    if (count _secured >= 2) then {
        _route = [_desk,_desk,localize "STR_AFW_R06_DEPOT_PLACE",
            "Two districts have sent their backing. Lantern Liaison will pass on the registrar’s report.",false];
    } else {
        if ((((_campaign get "districts") get (_east # 0)) get "status") == "withdrawing") then {
            _route = [_desk,_desk,localize "STR_AFW_R06_DEPOT_PLACE",
                "The occupation is leaving. Lantern Liaison will report when the local council is ready to send delegates.",false];
        };
    };
};
if (count _op == 0 && {AFW_state get "active" == ""} && {_assembly getOrDefault ["status",""] == "idle"} && {((_campaign get "closed") getOrDefault ["east-depot",[]]) param [3,""] == "operating"}) then {
    private _east = AFW_campaignWorld # 2;
    private _district = (_campaign get "districts") get "east";
    private _next = switch (_district get "status") do {
        case "withdrawing": {"Read the post notice while the soldiers assemble."};
        case "civilian handover": {"Ask Litia, the council clerk at the post table, who holds the keys."};
        default {"Read the eastern post notice for the current authority."};
    };
    _route = [_east # 4,_east # 4,"Ouméré district post",_next,false];
};
_route
