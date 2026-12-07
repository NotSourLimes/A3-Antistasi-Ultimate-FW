// Public reasons, commitments and known areas. Roster, private opinions and hostile positions stay server-side.
private _campaign = AFW_state get "campaign";
private _active = _campaign get "active";
private _teams = _campaign get "teams";
private _districts = _campaign get "districts";
private _closed = _campaign get "closed";
private _applied = _campaign get "applied";
private _idle = count _active == 0 && {AFW_state get "active" == ""} && {(AFW_state getOrDefault ["priorities",createHashMap]) getOrDefault ["field",""] == ""};
private _actions = [];
private _map = [];
private _lines = [];
private _kind = _active getOrDefault ["kind",""];
private _stage = _active getOrDefault ["stage",""];
private _status = "";
private _board = [];
_lines pushBack ((_campaign getOrDefault ["withdrawal",createHashMap]) getOrDefault ["note","District desk: A council mandate can open talks. The posts still receive separate orders."]);
private _service=AFW_state getOrDefault ["serviceRun",createHashMap];
if (count _service > 0) then {
    _lines pushBack (_service get "note");
    _lines pushBack (_service getOrDefault ["assignmentNote","Sela Manu: We can cover Nasua or collect people from Momea. If the station car is away and transport is funded, we will collect them. Otherwise we will cover the workshop."]);
    { private _note=_service getOrDefault [_x,""]; if (_note != "") then {_lines pushBack _note} } forEach ["fieldNote","receiverReport","shopNote","caseNote"];
    if (_service getOrDefault ["witnessShared",false]) then {_lines pushBack (_service get "witness")};
    if ((_service get "phase") in ["scheduled","delivery","patrol"]) then {
        _map pushBack ["clinic-road",(AFW_state get "anchors") get "enquiryRoad","Momea workshop | reported service route"];
    };
};

{
    _x params ["_district","_name","_places","_postMarker","_postPos","_sites"];
    private _d = _districts get _district;
    private _departure = _d getOrDefault ["departure",createHashMap];
    if ((_departure getOrDefault ["phase",""]) in ["assembly","consolidated","boarding"]) then {
        _map pushBack ["muster-"+_district,_departure get "muster",_name+" | reported assembly clearing"];
    };
    _lines pushBack format ["%1 | %2. %3",_name,_d get "status",_d get "reason"];
    if ("shelterNotice" in _d) then {_lines pushBack (_d get "shelterNotice")};
    if ("islandTerms" in _d) then { _lines pushBack (_d get "islandTerms") };
    _map pushBack ["post-" + _district,_postPos,_name + " | " + (if (_d get "status" == "civilian handover") then {"council desk · no military patrol"} else {_d get "status"})];
    {
        _x params ["_town","_label","","","_pos"];
        private _t = (_d get "towns") get _town;
        private _state = _t get "status";
        private _task = _district + "-civic-" + _town;
        private _renewal = _state in ["disputed","suspended"];
        private _held = "";
        {
            if (_y # 0 == _district && {_y # 1 == _town}) then {
                _held = _x + " is covering the desk.";
                if (_y # 2 != "") then {
                    private _place = ["on field duty","in Lami"] select (_kind == "recovery" && {_active get "id" == _y # 2});
                    _held = format ["%1 is %2. Nobody is covering this desk.",_x,_place];
                };
            };
        } forEach _teams;
        _lines pushBack format ["%1 | %2. %3 %4",_label,_state,_t get "reason",_held];
        _map pushBack [_district + "-" + _town,_pos,_label + " civic desk | " + _state];
        _actions pushBack ["Read " + _label + " civic notice","notice/" + _district + "/" + _town,_pos,15,false];
        if (_state in ["invited","disputed"]) then {
            {
                if (_y # 2 == "" && {_y # 0 == "" || {_y # 0 != _district || {_y # 1 != _town}}}) then {
                    private _labelAction = format ["Staff %1 with %2",_label,_x];
                    if (_y # 0 != "") then {
                        private _assignment = _y;
                        private _origin = (AFW_campaignWorld select (AFW_campaignWorld findIf {_x # 0 == _assignment # 0})) # 2;
                        private _home = _origin select (_origin findIf {_x # 0 == _assignment # 1});
                        _labelAction = _labelAction + format [" (uncover %1)",_home # 1];
                    };
                    _actions pushBack [_labelAction,"staff/" + _district + "/" + _town + "/" + _x,_pos,18,false];
                    _actions pushBack [_labelAction,"staff/" + _district + "/" + _town + "/" + _x,_board,7,false];
                };
            } forEach _teams;
        };
        if (_idle && {_task in _closed} && {!(_task + "-agreement" in _closed)} && {!_renewal}) then {
            _actions pushBack ["Accept service agreement for " + _label,"agreement/" + _district + "/" + _town,_board,7,false];
        };
        if (_idle && {!((_task + (["","-renewed"] select _renewal)) in _closed)}) then {
            _actions pushBack [
                (["Accept service delivery for ","Accept charter recovery for "] select _renewal) + _label,
                "civic/" + _district + "/" + _town,_board,7,false
            ];
        };
    } forEach _places;
    private _audit = _district + "-civic-audit";
    private _atDesk = (keys _teams) findIf {private _duty = _teams get _x; _duty # 0 == _district && {_duty # 1 != ""} && {_duty # 2 == ""}} >= 0;
    if (_d get "status" == "operating" && {_atDesk} && {_idle}) then {
        if (_idle && {!(_audit in _applied)}) then {
            _actions pushBack ["Ask the liaison to verify " + _name,"audit/" + _district,_sites get "audit",14,false];
        };
        if (!(_d get "terms")) then {
            _actions pushBack ["Ask the liaison to negotiate safe passage","terms/" + _district,_sites get "audit",14,false];
        };
        if (!(_d get "stoodDown")) then {
            _actions pushBack ["Offer a local stand-down","stand/" + _district,_sites get "audit",14,false];
        };
    };
    _actions pushBack ["Return to HQ from district post","return",_postPos,55,true];
    _actions pushBack ["Read " + _name + " post notice","post/" + _district,_postPos,22,false];
    _actions pushBack ["Visit " + _name + " post","postTravel/" + _district,_board,7,true];
    _actions pushBack ["Visit " + _name + " civic desk","deskTravel/" + _district,_board,7,true];
} forEach AFW_campaignWorld;

private _north = (AFW_campaignWorld # 0) # 0;
private _south = (AFW_campaignWorld # 1) # 0;
private _east = (AFW_campaignWorld # 2) # 0;
private _assembly = _campaign get "assembly";
private _mandate = _assembly get "status";
private _backers = call AFW_fnc_assemblyBackers;
private _hall = call AFW_fnc_assemblySite;
private _depSite = (AFW_campaignWorld # 2 # 5) get "refuge";
_map pushBack ["depot-road-shelter",_depSite,"Ouméré roadside shelter"];
_actions pushBack ["Visit Ouméré roadside shelter","refugeTravel/" + _east,_board,7,true,"Solo shortcut to the yellow shelter marker. Speak to Alain there to find out who needs an escort."];
if (_idle) then {
    if (((_closed getOrDefault [_north + "-council",[]]) param [3,""]) in ["","postponed"]) then {
        _actions pushBack [localize "STR_AFW_R06_COUNCIL_OFFER","council",_board,7,false];
    };
    if (((_closed getOrDefault [_east + "-depot",[]]) param [3,""]) in ["","postponed"]) then {
        _actions pushBack ["The Last Shift | Accept Ouméré depot escort","depot",_board,7,false,"The clinic needs fuel. Escort Alain and Mina from the roadside shelter and protect them while they start the depot pump."];
        _actions pushBack ["Accept the depot escort","depotField",(AFW_campaignWorld # 2 # 5) get "refuge",16,false,"Alain and Mina need an escort. The clinic pays for an operating depot. Bringing the workers to shelter still earns a rescue payment if the site falls."];
    };
    if (!("Island Civic Volunteers" in _teams) &&
        {(keys _districts) findIf {(_districts get _x) get "status" == "civilian handover"} >= 0 ||
            {((_closed getOrDefault [_east + "-depot",[]]) param [3,""]) in ["signed","operating"]}}) then {
        _actions pushBack [localize "STR_AFW_R06_RECRUIT","recruit",_board,7,false];
    };
    if (_mandate != "idle") then {
        _actions pushBack [localize "STR_AFW_R06_ASSEMBLY_READ","readAssembly",_hall,20,false];
        _actions pushBack [localize "STR_AFW_R06_ASSEMBLY_TRAVEL","assemblyTravel",_board,7,true];
    };
    if !((_south + "-recovery") in _closed) then {
        _actions pushBack [localize "STR_AFW_R06_LAMI_OFFER","recovery",_board,7,false];
    };
};
if (_idle && {!(_campaign get "practice")} && {_campaign get "review" == 0} &&
    {A3A_saveData getOrDefault ["startType",""] == "new"} &&
    {A3A_saveData getOrDefault ["name",""] in ["AFW Release 5 Exercise","AFW Release 6 Exercise","AFW Last Post","AFW Field Issue"]}) then {
    if (A3A_saveData get "name" in ["AFW Last Post","AFW Field Issue"]) then {
        _actions pushBack ["Stage The Last Shift at Ouméré","lastShift",_board,7,true,"Disposable exercise. Escort the pump crew, then visit the eastern post to see who takes the keys."];
    } else {
    if (A3A_saveData get "name" == "AFW Release 5 Exercise") then {
        _actions pushBack ["Stage late-campaign exercise","practice",_board,7,true];
    } else {
        _actions pushBack [localize "STR_AFW_R06_EXERCISE_ACTION","islandPractice",_board,7,true];
    };
    };
};
{
    private _description = if (_y # 2 != "") then {if (_y # 2 == "east-shelter-relief") then {"carrying emergency fuel to Ouméré shelter"} else {"on field duty"}} else {
        if (_y # 0 == "") then {"available for a civic desk"} else {"staffing " + (_y # 1)}
    };
    _lines pushBack format ["%1 | %2",_x,_description];
} forEach _teams;

if (_kind != "") then {
    private _position = _active get "position";
    private _district = _active get "district";
    private _sites = (AFW_campaignWorld select (AFW_campaignWorld findIf {_x # 0 == _district})) # 5;
    _actions pushBack ["Solo: Travel to the briefing point","travel",_board,7,true];
    _actions pushBack ["Return to HQ from district operation","return",_position,140,true];
    _map pushBack ["operation-site",_position,["Operation meeting point","Civic delivery point"] select (_kind == "civic")];
    switch (_kind) do {
        case "depot": {
            _status = "Ouméré depot escort";
            private _shelter = _sites get "refuge";
            _map pushBack ["depot-shelter",_shelter,"Ouméré roadside shelter"];
            if (_stage == "briefed") then {
                _actions pushBack ["Escort the crew along the road","hear",_shelter,20,false,"Walk with Alain and Mina. If the road stays quiet, remain at the depot until the pump is working."];
                if (((_districts get _district) get "status") == "operating") then {
                    _actions pushBack ["Defend the depot (armed)","fight",_shelter,20,false,"An occupation detail will contest the depot. Fight while the workers start the pump. You can pull out to save them."];
                };
                _actions pushBack ["Leave the crew waiting","postpone",_shelter,20,false,"The clinic keeps the job open. There is no charge."];
            };
            if (_stage == "field" || {_stage == "escort" && {_active getOrDefault ["departed",false]}}) then {
                _actions pushBack ["Escort the workers to shelter","escort",_position,155,false,"Give up the pump and take the people back to the marked shelter."];
            };
            if (_active getOrDefault ["stalled",false]) then {
                _actions pushBack ["Guide the crew to the road","guideDepot",_position,175,false,"Get beside the stuck worker on clear ground first. You will still have to escort them to the destination."];
            };
        };
        case "council": {
            private _depot = _kind == "depot";
            _status = localize (["STR_AFW_R06_COUNCIL_TITLE","STR_AFW_R06_DEPOT_TITLE"] select _depot);
            if (_stage == "briefed") then {
                _lines pushBack localize (["STR_AFW_R06_COUNCIL_FIRST","STR_AFW_R06_DEPOT_FIRST"] select _depot);
                if (((_districts get _district) get "status") == "operating") then {
                    _actions pushBack [localize (["STR_AFW_R06_COUNCIL_FIGHT","STR_AFW_R06_DEPOT_FIGHT"] select _depot),"fight",_position,27,false];
                };
                _actions pushBack [localize (["STR_AFW_R06_COUNCIL_HEAR","STR_AFW_R06_DEPOT_HEAR"] select _depot),"hear",_position,27,false];
                _actions pushBack [localize "STR_AFW_R06_POSTPONE","postpone",_position,27,false];
            } else {
                if (_stage == "field") then {
                    _lines pushBack localize (["STR_AFW_R06_COUNCIL_NEXT","STR_AFW_R06_DEPOT_NEXT"] select _depot);

                    _actions pushBack [localize (["STR_AFW_R06_COUNCIL_ESCORT","STR_AFW_R06_DEPOT_ESCORT"] select _depot),"escort",_position,65,false];
                };
                if (_stage == "evacuating") then {
                    _lines pushBack localize "STR_AFW_R06_DELEGATE_NEXT";
                    _map pushBack ["council-refuge",_sites get "refuge",localize (["STR_AFW_R06_COUNCIL_REFUGE","STR_AFW_R06_DEPOT_REFUGE"] select _depot)];
                    _actions pushBack [localize (["STR_AFW_R06_COUNCIL_ACCOUNT","STR_AFW_R06_DEPOT_ACCOUNT"] select _depot),"account",_sites get "refuge",30,false];
                };
            };
        };
        case "recovery": {
            _status = "Lami missing crew";
            {
                _x params ["_who","_when","_statement"];
                _lines pushBack format ["%1 | %2/%3 %4:%5. %6",_who,_when # 2,_when # 1,_when # 3,_when # 4,_statement];
            } forEach (_active get "accounts");
            if (_stage == "briefed") then {
                if !(_active get "lead") then { _actions pushBack [localize "STR_AFW_R06_LAMI_ASK","lead",_position,18,false] };
                if (_active get "lead") then {
                    _actions pushBack [localize "STR_AFW_R06_LAMI_SEARCH","search",_position,22,false];
                    if (((_districts get _district) get "status") == "operating") then {
                        _actions pushBack [localize "STR_AFW_R06_LAMI_INSPECT","inspection",_position,22,false];
                    };
                };
                if ((_active get "team") == "") then {
                    {
                        if (_y # 2 == "") then {
                            private _trade = "no desk uncovered";
                            if (_y # 0 != "") then {
                                private _duty = _y;
                                private _home = (AFW_campaignWorld select (AFW_campaignWorld findIf {_x # 0 == _duty # 0})) # 2;
                                private _town = _home select (_home findIf {_x # 0 == _duty # 1});
                                _trade = "leaves " + (_town # 1) + " desk uncovered";
                            };
                            _actions pushBack [format ["Send %1 to Lami (%2)",_x,_trade],"assist/" + _x,_board,7,false];
                        };
                    } forEach _teams;
                };
            } else {
                private _bay = _active get "vehicleSite";
                _map pushBack ["crew-lead",_bay,localize "STR_AFW_R06_LAMI_LANE"];
                _actions pushBack [localize "STR_AFW_R06_LAMI_CREW","crew",_bay,25,false];
                if (_active get "team" == "" && {!(_active getOrDefault ["releasePapers",false])}) then {
                    if (_active getOrDefault ["vehicleProof",false]) then {
                        _actions pushBack ["Ask Mere for the offroad release papers","papers",_position,18,false];
                    } else {
                        _actions pushBack ["Record the offroad registration","registration",_bay,20,false];
                    };
                };
                _actions pushBack [localize "STR_AFW_R06_LAMI_TRUCK","crewVehicle",_bay,25,false];
                if (_active get "team" != "") then {
                    _lines pushBack (["The assigned team is arranging a safe handover.","The assigned team has secured the handover and a replacement key."] select (_active get "teamReady"));
                };
            };
        };
        case "civic": {
            _status = "Civic service delivery";
            _actions pushBack [["Deliver the civic service supplies","Hand the agreement to the liaison"] select (_active get "agreement"),"deliver",_position,15,false];
        };
    };
} else {
    if (_north + "-council" in _closed) then {
        _map pushBack ["council-return",(AFW_campaignWorld # 0 # 5) get "meeting","Nasua council hall | " + ((_closed get (_north + "-council")) # 3)];
    };
    private _depot = (_closed getOrDefault [_east + "-depot",[]]) param [3,""];
    if (_depot != "") then {
        private _eastSites = (AFW_campaignWorld # 2) # 5;
        _map pushBack ["depot-return",_eastSites get "meeting",localize "STR_AFW_R06_DEPOT_PLACE"];
        _actions pushBack ["Solo: Revisit Ouméré clinic depot","deskTravel/" + _east,_board,7,true];
        if (_depot == "evacuated") then {
            _map pushBack ["depot-workers",_eastSites get "refuge",localize "STR_AFW_R06_DEPOT_REFUGE"];
            _actions pushBack ["Solo: Visit the depot workers' shelter","refugeTravel/" + _east,_board,7,true];
        };
    };
    if (_south + "-recovery" in _closed) then {
        _actions pushBack ["Return to HQ from Lami","return",(AFW_campaignWorld # 1 # 5) get "meeting",125,true];
        _map pushBack ["lami-return",(AFW_campaignWorld # 1 # 5) get "meeting","Lami co-op | " + ((_closed get (_south + "-recovery")) # 3)];
        _actions pushBack ["Return to Lami service desk","deskTravel/" + _south,_board,7,true];
    };
};
{
    _x params ["_review","_incident","","_reason"];
    _lines pushBack format ["Council review %1. %2",_review,_reason];
} forEach (_campaign get "reports");
if (_mandate != "idle" || {count _backers > 0}) then {
    private _names = (AFW_campaignWorld select {(_x # 0) in _backers}) apply {_x # 1};
    private _remaining = _assembly getOrDefault ["deferredDistrict",""];
    private _remainingIndex = AFW_campaignWorld findIf {_x # 0 == _remaining};
    _lines pushBack format [localize "STR_AFW_R06_ASSEMBLY_BACKERS",_names joinString ", "];
    private _reported = _assembly getOrDefault ["reported",[]];
    private _when = if (_reported isEqualTo []) then {""} else {format [" at %1h%2",_reported # 3,_reported # 4]};
    _lines pushBack format ["Ouméré assembly registrar%1. %2",_when,_assembly getOrDefault ["note",localize "STR_AFW_R06_ASSEMBLY_NEED_BACKERS"]];
    if (_mandate == "mandate" && {_remainingIndex >= 0}) then {
        _lines pushBack format ["%1. %2",(AFW_campaignWorld # _remainingIndex) # 1,_assembly get "terms"];
    };
    _map pushBack ["assembly",_hall,localize "STR_AFW_R06_ASSEMBLY_PLACE"];
};
[_lines,_actions,_map,_status]
