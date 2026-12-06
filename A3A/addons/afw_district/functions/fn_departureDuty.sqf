params ["_profile","_district","_command","_observers"];
_profile params ["_id","","","", "_postPos"];
private _post = _district get "post";
private _craftClass = "B_Heli_Transport_03_unarmed_F";
private _duty = _district getOrDefault ["departure",createHashMap];
private _ordered = _command get "phase" == "ordered";
if (count _duty == 0) then {
    // Find a reachable clearing outside the post. Do not substitute open water for a landing site.
    private _lz = [];
    for "_ring" from 1 to 3 do {
        for "_bearing" from 0 to 330 step 30 do {
            private _pos = _postPos getPos [95 + 35*_ring,_bearing];
            _pos = _pos findEmptyPosition [0,45,_craftClass];
            if (_pos isEqualTo [] || {surfaceIsWater _pos} || {(surfaceNormal _pos) # 2 < 0.91}) then {continue};
            private _distance = _postPos distance2D _pos;
            private _dir = _postPos getDir _pos;
            private _land = true;
            for "_metres" from 0 to _distance step 8 do {
                if (surfaceIsWater (_postPos getPos [_metres,_dir])) exitWith {_land = false};
            };
            if (_land) exitWith {_lz = _pos};
        };
        if (_lz isNotEqualTo []) exitWith {};
    };
    if (_lz isNotEqualTo []) then {
        private _exit = [worldSize + 900,_lz # 1,110];
        _duty = createHashMapFromArray [["phase","assembly"],["people",createHashMap],["muster",_lz],
            ["exit",_exit],["airPos",+_lz],["airDamage",0],["airMobile",true],["airDir",90]];
        _district set ["departure",_duty];
        [_id,"post","waiting","assembly",_lz] call AFW_fnc_campaignLog;
    };
};
if (count _duty == 0) exitWith {};
private _phase = _duty get "phase";
if (_phase in ["legacy handover","released"]) exitWith {};
private _people = _duty get "people";
private _lz = _duty get "muster";
private _active = (AFW_state get "campaign") get "active";
private _out = false;
private _roadDuty = AFW_state getOrDefault ["serviceRun",createHashMap];
private _truckAway = (_roadDuty getOrDefault ["phase",""]) in ["scheduled","delivery","patrol"];
{
    if !(_y # 0 in ["fit","recovering"]) then {continue};
    if (_x in _people) then {continue};
    if (_id == "north" && {_truckAway} && {_x in (_roadDuty get "crew")}) then {
        _y set [2,"LR-SERVICE-01"]; _out = true; continue
    };
    private _ticket = _y # 2;
    if (_ticket find "LR-SHIFT-"==0 || {_ticket in ["LR-RELIEF-01","NAS-WATCH","NAS-PATROL"]} || {_ticket == "NAS-ROAD-01"} || {_ticket == "LR-SERVICE-01"} || {_ticket != "" && {_ticket == (_active getOrDefault ["id","-"])}} ||
        {_ticket == "yard" && {AFW_state get "active" == "nasua"}}) then {_out = true; continue};
    private _serviceMember = (_roadDuty getOrDefault ["crew",createHashMap]) getOrDefault [_x,[]];
    if (_serviceMember isNotEqualTo [] && {!(_serviceMember # 0)}) then {_y set [0,"lost"]; continue};
    private _unit = AFW_objects getOrDefault [_x,objNull];
    if (isNull _unit) then {_unit = AFW_serviceObjects getOrDefault [_x,objNull]};
    if (isNull _unit) then {_unit = AFW_campaignObjects getOrDefault [_x,objNull]};
    if (!isNull _unit && {!alive _unit}) then {_y set [0,"lost"]; continue};
    if (!isNull _unit && {!local _unit}) then {_out = true; continue};
    private _pos = if (isNull _unit) then {+_postPos} else {getPosATL _unit};
    private _damage = 0;
    if (!isNull _unit) then {
        AFW_departureUnits set [_x,_unit]; _damage = damage _unit;
        AFW_objects deleteAt _x; AFW_serviceObjects deleteAt _x; AFW_campaignObjects deleteAt _x;
        unassignVehicle _unit; [_unit] orderGetIn false;
    } else {
        private _prior = ((AFW_state get "serviceRun") getOrDefault ["crew",createHashMap]) getOrDefault [_x,[]];
        if (_prior isNotEqualTo []) then {_pos = +(_prior # 2); _damage = _prior # 1};
        private _roster = (AFW_state get "roster") getOrDefault [_x,[]];
        if (_roster isNotEqualTo [] && {_ticket == "yard occupation"}) then {_pos = +(_roster # 1); _damage = _roster # 3};
    };
    _people set [_x,["march",_pos,_damage]];
    _y set [2,"departure"];
} forEach _post;
private _airPos = _duty get "airPos";
private _craft = AFW_departureAircraft getOrDefault [_id,objNull];
private _group = AFW_departureGroups getOrDefault [_id,grpNull];
private _physical = !isNull _group || {!isNull _craft} || {(keys _people) findIf {_x in AFW_departureUnits} >= 0};
private _range = [650,viewDistance max 1300] select _physical;
private _seen = _observers findIf {
    private _watcher = _x;
    _watcher distance2D _airPos < _range || {(values _people) findIf {_x # 0 != "lost" && {_watcher distance2D (_x # 1) < _range}} >= 0}
} >= 0;
if (!_seen && {_physical}) then {
    private _targets = (keys _people) apply {AFW_departureUnits getOrDefault [_x,objNull]};
    _targets pushBack _craft;
    _seen = _observers findIf {
        private _observer = _x;
        _targets findIf {!isNull _x && {_observer distance _x <= 12000} &&
            {([_observer,"VIEW",_x] checkVisibility [eyePos _observer,aimPos _x]) > 0.1}} >= 0
    } >= 0;
};
if (!isNull _group && {!local _group}) exitWith {_group setGroupOwner 2};
if (!isNull _craft && {!local _craft || {(crew _craft) findIf {isPlayer _x} >= 0}}) exitWith {};
private _ids = keys _people;
_ids sort true;
private _living = _ids select {(_people get _x) # 0 != "lost"};
private _flying = _phase == "flight";
if (!(_duty get "airMobile") && {!(_duty getOrDefault ["groundedReported",false])}) then {
    _duty set ["groundedReported",true];
    [_id,"lift",_phase,"grounded","No departure confirmed. Remaining personnel retain their last known positions."] call AFW_fnc_campaignLog;
};
if (!_seen && {_physical}) then {
    {private _unit = AFW_departureUnits getOrDefault [_x,objNull];
        if (!isNull _unit && {alive _unit}) then {deleteVehicle _unit};
        AFW_departureUnits deleteAt _x;
    } forEach _ids;
    if (!isNull _craft && {_duty get "airMobile"}) then {deleteVehicle _craft; AFW_departureAircraft deleteAt _id; _craft = objNull};
    if (!isNull _group) then {deleteGroup _group; AFW_departureGroups deleteAt _id; _group = grpNull};
};
if (_seen && {_living isNotEqualTo []}) then {
    if (isNull _group) then {_group = createGroup [Occupants,true]; AFW_departureGroups set [_id,_group]};
    if (_phase in ["boarding","flight"] && {isNull _craft}) then {
        _craft = createVehicle [_craftClass,_airPos,[],0,["NONE","FLY"] select _flying];
        _craft setPosATL _airPos; _craft setDir (_duty get "airDir"); _craft setDamage (_duty get "airDamage");
        if !(_duty get "airMobile") then {_craft setFuel 0};
        _craft setVariable ["AFW_actorId","departure-air-"+_id,true]; _craft lock 2;
        AFW_departureAircraft set [_id,_craft];
    };
    {
        private _entry = _people get _x;
        private _unit = AFW_departureUnits getOrDefault [_x,objNull];
        private _fresh = isNull _unit;
        if (_fresh) then {
            _unit = _group createUnit ["B_Soldier_F",_entry # 1,[],2,"NONE"];
            _unit setDamage (_entry # 2); AFW_departureUnits set [_x,_unit];
        };
        if (group _unit != _group) then {[_unit] joinSilent _group};
        if (_unit getVariable ["AFW_actorId",""] != "departure-"+_x) then {_unit setVariable ["AFW_actorId","departure-"+_x,true]};
        if (local _unit) then {
            if (_entry # 0 == "march" && {unitReady _unit || {_fresh} || {!(_unit getVariable ["AFW_marching",false])}}) then {
                _unit enableAI "PATH"; _unit enableAI "MOVE"; _unit doMove _lz; _unit setVariable ["AFW_marching",true];
            };
            if (!isNull _craft && {_duty get "airMobile"} && {vehicle _unit == _unit}) then {
                if (_forEachIndex == 0) then {_unit assignAsDriver _craft} else {_unit assignAsCargo _craft};
                if (_fresh && {_flying || {_entry # 0 == "embarked"}}) then {
                    if (_forEachIndex == 0) then {_unit moveInDriver _craft} else {_unit moveInCargo _craft};
                } else {[_unit] orderGetIn true};
            };
        };
        if (!isNull _craft && {vehicle _unit == _craft}) then {_entry set [0,"embarked"]};
    } forEach _living;
};
{
    private _entry = _people get _x;
    if (_entry # 0 != "march") then {continue};
    private _pos = _entry # 1;
    if (!_seen) then {
        private _next = _pos getPos [2.5 min (_pos distance2D _lz),_pos getDir _lz];
        if (!surfaceIsWater _next) then {_pos = _next; _entry set [1,_next]};
    };
    if (_pos distance2D _lz <= 16) then {_entry set [0,"muster"]; (_post get _x) set [2,"muster"]};
} forEach _living;
if (_phase == "assembly" && {!_out} && {_living findIf {(_people get _x) # 0 == "march"} < 0}) then {
    _phase = "consolidated"; _duty set ["phase",_phase];
    _district set ["status","civilian handover"];
    _district set ["reason",format ["Post clerk: %1 has the keys. Military road assignments from this post have ended.",_district get "successor"]];
    private _news = format ["%1 post clerk: The soldiers assembled outside the post. %2 took the keys. Local police are still taking calls.",_profile # 1,_district get "successor"];
    (AFW_state get "campaign") set ["postNews",_news];
    [_id,"post","assembly",_phase,_living] call AFW_fnc_campaignLog;
};
if (_phase == "consolidated" && {_ordered}) then {
    _phase = "boarding"; _duty set ["phase",_phase];
};
if (_phase == "boarding" && {_duty get "airMobile"} && {!_seen || {
    !isNull _craft && {alive driver _craft} && {_living findIf {vehicle (AFW_departureUnits get _x) != _craft} < 0}
}}) then {
    _phase = "flight"; _duty set ["phase",_phase];
    {(_people get _x) set [0,"embarked"]; (_post get _x) set [2,"embarked"]} forEach _living;
    [_id,"lift","boarding",_phase,_living] call AFW_fnc_campaignLog;
};
private _exit = _duty get "exit";
if (_phase == "flight" && {_duty get "airMobile"}) then {
    if (_seen) then {
        if (!isNull _craft && {alive driver _craft} && {local driver _craft} && {unitReady driver _craft || {!(_craft getVariable ["AFW_airborne",false])}}) then {
            _craft flyInHeight 110; driver _craft doMove _exit; _craft setVariable ["AFW_airborne",true];
        };
    } else {
        _airPos = _airPos getPos [45 min (_airPos distance2D _exit),_airPos getDir _exit];
        _airPos set [2,110]; _duty set ["airPos",_airPos];
        {(_people get _x) set [1,+_airPos]} forEach _living;
    };
};
private _overseas = _phase == "flight" && {_duty get "airMobile"} && {_airPos # 0 > worldSize} && {surfaceIsWater _airPos} && {!_seen};
if (_ordered && {!_out} && {_living isEqualTo [] || {_overseas}} && {_district get "status" == "civilian handover"}) then {
    {(_post get _x) set [0,"departed"]; (_post get _x) set [2,"overseas"]} forEach _living;
    (_command get "receipts") set [_id,[_id,+date,+_living,+_airPos]];
    _duty set ["phase","released"];
    [_id,"departure",_phase,"released",_living] call AFW_fnc_campaignLog;
};
