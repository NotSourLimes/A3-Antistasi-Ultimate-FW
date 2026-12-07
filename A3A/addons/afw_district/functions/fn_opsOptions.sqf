// Read the published board once. Every state-changing action revalidates on the server.
params ["_mode"];
private _board = AFW_board # 1;
private _active = _board get "active";
private _atHQ = player distance2D mapX <= 7;
private _solo = call AFW_fnc_soloTools;
private _rows = if (_mode=="operations") then {[_board,_atHQ] call AFW_fnc_contractRows} else {[]};
private _add = {
    params ["_name","_code","_channel",["_why",""]];
    _rows pushBack [_name,_why,_code,_channel];
};
private _balloon=_board getOrDefault ["balloon",[]];
if (_balloon isNotEqualTo []) then {
    _balloon params ["_state","_holder","_position","_charge"];
    if (_mode=="supplier" && {[player] call AFW_fnc_atSupply} && {_state=="store" || {_state=="spent" && {_holder==getPlayerUID player}}}) then {
        ["Sign out or recharge balloon","balloonIssue","freeField","One recoverable district kit. Six minutes of daylight observation."] call _add;
    };
    if (_mode=="field" && {_state=="carried"} && {_holder==getPlayerUID player}) then {["Raise tethered balloon","balloonPlace","freeField"] call _add};
    if (_mode=="field" && {_state in ["deployed","exhausted"]} && {player distance2D _position<6}) then {["Recover balloon kit","balloonRecover","freeField"] call _add};
};
if (_mode=="share") then {
    {_x params ["_key","_report"];_report params ["_source","_when","_grid","_text"];
     [format ["%1 · %2 · %3",_source,_grid,[_when # 3+(_when # 4)/60,"HH:MM"] call BIS_fnc_timeToString],"share/"+_key,"freeField",_text] call _add;
    } forEach (_board getOrDefault ["shareable",[]]);
};
private _kit=_board getOrDefault ["camera",[]];
if (_kit isNotEqualTo [] && {_mode=="supplier"} && {[player] call AFW_fnc_atSupply} && {_kit # 0=="store"}) then {
    ["Sign out field camera","cameraIssue","freeField","One shared camera. Deploy facing the road from Local actions."] call _add;
};
if (_mode=="field") then {
    if (((_board get "overdue") # 0) in ["clerk","witness"]) then {
        ["Ask station for Miri's signed stop","checkSlip","overdue",(_board get "overdue") # 9] call _add;
    };
    ["Mark a possible destination","note","fieldMap","Click a place on the map. Your team will see it as a hypothesis."] call _add;
    if (_kit isNotEqualTo []) then {
        if (_kit # 0=="carried" && {_kit # 1==getPlayerUID player}) then {["Set up field camera","cameraPlace","freeField","Face the road. Camera 01 records visible movement in daylight."] call _add};
        if (_kit # 0 in ["deployed","broken"] && {player distance2D (_kit # 2)<5}) then {["Recover field camera","cameraRecover","freeField"] call _add};
    };
    private _turning=_board getOrDefault ["turningSite",[]];
    if (_turning isNotEqualTo [] && {player distance2D _turning<=7} && {isNull objectParent player}) then {
        ["Read the turning receiving book","postBook","freeField","Copy the latest dated relief entry to the tablet."] call _add;
    };
    ["Report a patrol at the Nasua turning","sighting","roadDuty","Send a first-hand sighting without taking a contract."] call _add;
    ["Report an occupation transport","convoySight","freeField","Report a visible transport to the field tablet."] call _add;
    private _nearIds=(nearestObjects [player,["Man"],9]) apply {_x getVariable ["AFW_actorId",""]};
    {
        _x params ["_town","_owner","_actor","_neighbour","_resident"];
        if (_actor in _nearIds) then {
            ["Ask "+_owner+" about the road","askRoad-"+_town,"freeField"] call _add;
            ["Ask "+_owner+" for the quad keys","keys-"+_town,"freeField"] call _add;
            ["Check the returned quad with "+_owner,"checkStand-"+_town,"freeField"] call _add;
        };
        if (_resident in _nearIds) then {["Ask "+_neighbour+" about the quad","neighbour-"+_town,"freeField"] call _add};
        if (_nearIds findIf {_x in ["LR-DUTY-01-A","LR-DUTY-01-B"]}>=0) then {
            private _place=["Nasua","Momea"] select (_town=="MOM");
            ["Ask about the "+_place+" call","station-"+_town,"freeField"] call _add;
            ["Account for the "+_place+" quad","resolve-"+_town,"freeField","Show your loan slip or confirm its return."] call _add;
        };
    } forEach [["NAS","Ema","NAS-COL-01/clerk","Niko","NAS-COL-01/resident"],["MOM","Toma","MOM-SHOP-01","Lina","MOM-CARE-01"]];
};
private _busy = _active != "" || {_board get "campaignBusy"} || {((_board getOrDefault ["priorities",[]]) param [1,""])!=""};
private _freight=_board getOrDefault ["priorities",[]];
if (_freight isNotEqualTo []) then {
    private _choice=_freight # 0;
    private _clinic=_freight # 6;
    private _bay=_freight # 9;

    if (_atHQ && {_solo} && {_mode=="solo"} && {_choice==""}) then {
        ["Stage district priorities","stage","priorities","Restart the dispatch decision window. Choose either call under Field contracts."] call _add;
    };
    if (_mode=="field" && {_choice!=""} && {(nearestObjects [player,["Man"],9]) findIf {_x getVariable ["AFW_actorId",""]==(_board get "bookingContact")}>=0}) then {["Ask Toma about workshop bookings","bookings","street"] call _add};
    if (_mode=="field" && {_choice!=""} && {player distance2D _bay<=12}) then {["Check clinic receiving book","observe","priorities"] call _add};
    if (_mode=="field" && {_clinic=="received"} && {vehicle player distance2D _bay<=16}) then {["Refuel at the clinic bay","refill","priorities","Drive a vehicle into the bay. One reserve load is available."] call _add};
};
if (_mode == "operations" && {_atHQ}) then {
    if (!_busy && {_board get "momea" == "offered"}) then {
        ["Accept Momea enquiry","accept","momea","Take Mika Nali a utility work order and cooperate with the station if its crew visits."] call _add;
    };
    if (!_busy && {_board get "nasua" == "offered"} && {_board get "northOperating"}) then {
        ["Accept Nasua defence (armed)","accept","nasua","Protect the mechanics while they repair the workshop offroad. If the yard falls, take the crew to the refuge."] call _add;
    };
};
if (_mode=="field" && {_active=="road"}) then {
    if (((_board get "roadDuty") # 1)=="observe") then {
        ["Report the road detail to Sela","report","roadDuty","Call from a clear view of the patrol at the workshop turning."] call _add;
    };
    ["Break off and keep the booking","leave","roadDuty","Sela keeps the load and can offer this job again at HQ."] call _add;
};
if (_mode == "field" && {_board get "servicePhase" != ""}) then {
    ["Locate Momea service road","road","localMap","The workshop expects an occupation truck. Mark the reported road. From the field you can observe it, report a sighting, or intervene."] call _add;
};
if (_mode == "field" && {_board get "servicePhase" in ["delivery","patrol"]}) then {
    ["Report occupation service truck","sighting","service","Send the desk a sighting if you can see the truck."] call _add;
};
if (_mode == "liaison" && {_board get "serviceAssigned" == ""}) then {
    ["Recommend clinic pickup","clinic","service","Lantern Liaison needs 20 resistance credits for the transport. Otherwise the team covers Nasua."] call _add;
    ["Recommend workshop cover","yard","service","Lantern Liaison will cover Nasua on foot. The resistance retains its transport funds."] call _add;
};
if (_mode == "supplier") then {
    {
        _x params ["_key","_label"];
        private _pos=_board getOrDefault [_key,[]];
        if (_pos isNotEqualTo []) then {[format ["Locate %1 (grid %2)",_label,mapGridPosition _pos],_key,"knownSite","Known workplace. Check dated reports before travelling."] call _add};
    } forEach [["turningSite","Nasua receiving book"],["station","La Rochelle station"]];
    private _reports=(_board get "fieldReports") select {(_x # 0) in ["Roadside resident","Field camera 01","Tethered balloon 01","Harbour Watch","Nasua receiving book","Ema Viri"]};
    private _latest="No field report received yet.";
    if (_reports isNotEqualTo []) then {
        private _byTime=_reports apply {[_x param [6,-1],_forEachIndex]};_byTime sort false;
        (_reports # (_byTime # 0 # 1)) params ["_source","_when","_grid","_line"];
        _latest=format ["%1, %2/%3 %4, grid %5: %6",_source,_when # 2,_when # 1,[_when # 3+(_when # 4)/60,"HH:MM"] call BIS_fnc_timeToString,_grid,_line];
    };
    ["Read district road reports","road","tablet",_latest+" Follow the sighting now, or speak to Ema during desk hours. When you return, the receiving book at Nasua lists the result actually filed."] call _add;
    ["Check the workshop appointment","desk","supplierUI",(_board get "overdue") # 9] call _add;
    ["View supplier and ledger","details","supplierUI","Review the team's credits, past payments and the pickup."] call _add;
    if ((_board get "delivery") isNotEqualTo []) then {
        ["Locate supplier offroad","offroad","localMap","Mark AFW HQ02 on the map. This leaves the vehicle and your position unchanged."] call _add;
    };
    if (_board get "transportStatus"!="available") then {
        ["Offroad: "+(_board get "transportStatus"),"details","supplierUI","For a supply hold, deliver the workshop spares. For a paid vehicle use Locate supplier offroad. The sponsor still issues gear free."] call _add;
    };
    if ([player] call AFW_fnc_atSupply) then {
        if !(_board get "contributed") then {
            private _balance=_board get "balance";
            private _fund=_board get "resistanceFund";
            ["Contribute 30 to resistance transport","contribute","hq",format ["One district contribution. PMC %1 to %2. Resistance %3 to %4.",_balance,_balance-30,_fund,_fund+30]] call _add;
        };
        if (_board get "transportStatus" == "available") then {
            [format ["Buy PMC offroad (%1 credits)",(_board get "prices") # 0],"confirm","supplierUI","Orders one team-owned offroad. Review the price and balance before confirming."] call _add;
        };
        if !(_board get "relayOrdered") then {
            ["Buy district dispatch receiver (40 credits)","relay","hq","Receives delayed partial traffic when the station assigns its car. Also relays a confirmed arrival in Momea."] call _add;
        };
        if (_board get "recoverTransport") then { ["Recover stranded offroad","recoverTransport","hq","Reassigns the existing vehicle to a safe pickup. No new purchase."] call _add };
        if (_board get "transportStatus" == "pending" && {!(_board get "supplierRecovering")}) then {
            ["Cancel pending offroad purchase","cancelTransport","hq","Cancels the outstanding delivery and refunds its cost."] call _add;
        };
        private _issue = missionNamespace getVariable ["AFW_fieldIssue",[]];
        if (_issue isNotEqualTo []) then {
            private _kit = _issue # 0;
            private _names = [_kit # 0,_issue # 1 # 0,_kit # 3,_kit # 4,_kit # 5] apply {getText (configFile >> "CfgWeapons" >> _x >> "displayName")};
            _names pushBack getText (configFile >> "CfgVehicles" >> (_kit # 6) >> "displayName");
            if (count (_issue param [5,[]]) == 10) then {
                ["Reissue PMC Field Draft","reissue","hq","Sponsor pays. Free refit of worn equipment. Store loose uniform and vest items first. Your worn backpack and its contents stay with you."] call _add;
            } else {
                ["Reissue sponsor kit","reissue","hq","Free. " + (_names joinString ", ") + ". Retains your equipped pack and cargo."] call _add;
            };
            ["Fit or remove field face covering","field facewear","hq","Appearance only. Store other glasses first."] call _add;
        };
    };
};
if (_mode == "solo" && {_solo}) then {
    ["Return to HQ on foot","hq","fieldRoute","Dismount before travelling. Your vehicle stays where you left it."] call _add;
    if ((((AFW_board # 1) get "fieldRoute") # 0) isNotEqualTo []) then {
        ["Travel to objective","onward","fieldRoute","Moves you on foot to the marked approach. Vehicles stay where you parked them."] call _add;
    };
};
if (_mode == "solo" && {_solo} && {_atHQ}) then {
    if (!_busy && {_board get "servicePhase" != ""}) then {
        private _closed=_board get "servicePhase" in ["completed","disabled","abandoned"];
        [["Visit Momea service road","Revisit Momea service road"] select _closed,"serviceRoad","fieldRoute","Solo travel on foot from HQ to the village approach. Check the field tablet for the latest workshop report."] call _add;
    };
    if (_board get "transportStatus" == "ready at pickup") then {
        ["Travel to supplier pickup","supplierVisit","hq","Solo shortcut. You appear on foot at the pickup, beside AFW HQ02."] call _add;
    };
    if ((_board get "districtDesk") isNotEqualTo []) then {
        ["Visit the district desk","districtVisit","hq"] call _add;
    };
    private _nasua = (_board get "nasuaReceipt") param [1,""];
    if (_active == "" && {_nasua in ["held","rescued"]}) then {
        [["Revisit the Nasua workshop","Visit the Nasua refuge"] select (_nasua == "rescued"),"revisit","nasua"] call _add;
    };
    if (_active == "" && {_board get "momea" != "offered"}) then { ["Revisit Momea","travel","momea"] call _add };
};
if (_mode == "field") then {
    if (_board get "momea" == "enquiry" && {_board get "duty" == "attending"} &&
        {player distance2D (_board get "momeaArea") < 60}) then {
        ["Show work order to the duty officer","explain","momea","Approach the officer on foot and show the papers."] call _add;
    };
    if (_active == "nasua") then {
        private _yard = player distance2D (_board get "yard");
        if (_yard < 28 && {_board get "secure"} && {_board get "repairTime" >= 75}) then {
            ["Report the secured yard","secure","nasua","The mechanics have finished. Report that the coalition is holding the yard."] call _add;
        };
        if (_yard < 175) then { ["Call off the Nasua defence","withdraw","nasua","Ends the defence. The coalition gives up the workshop."] call _add };
        if (_board get "nasua" == "evacuating" && {_board get "crewAtRefuge" > 0} &&
            {player distance2D (_board get "refuge") < 32}) then {
            ["Confirm the crew rescue","rescue","nasua","Check in with the survivors at the refuge."] call _add;
        };
    };
    if ((_board get "recovery") isNotEqualTo [] && {player distance2D (_board get "recovery") < 8}) then {
        ["Recover coalition supply cache","recovery","hq"] call _add;
    };
    if ((_board get "districtDesk") isNotEqualTo [] && {player distance2D (_board get "districtDesk") < 12}) then {
        ["Speak to district liaison","districtTalk","hq"] call _add;
    };
};
{
    _x params ["_label","_code","_pos","_radius","_onlySolo",["_why",""]];
    if (_onlySolo && {!_solo}) then {continue};
    if (player distance2D (if (_pos isEqualTo []) then {getPosATL mapX} else {_pos}) > _radius) then {continue};
    if (_code in ["travel","return"]) then {continue};
    private _kind = (_code splitString "/") # 0;
    private _list = if (_onlySolo) then {"solo"} else {
        if (_pos isEqualTo []) then {
            if (_kind in ["depot","recovery","council","assist"]) then {"operations"} else {"liaison"}
        } else {"field"}
    };
    private _depotChoices = ["depotField","hear","fight","postpone","escort","guideDepot"];
    private _lamiChoices = ["lead","search","inspection","papers","registration","crew","crewVehicle"];
    private _isDepot = _board getOrDefault ["depotActive",false];
    if (_mode == _list || {_mode == "depot" && {_kind in _depotChoices} && {_isDepot || {_kind == "depotField"}}} ||
        {_mode == "lami" && {_kind in _lamiChoices}}) then {
        [_label,_code,"strategy",_why] call _add;
    };
} forEach ((_board get "campaign") # 1);
_rows
