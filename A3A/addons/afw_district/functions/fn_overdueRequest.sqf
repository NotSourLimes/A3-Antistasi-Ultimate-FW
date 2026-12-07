// Network sender and team membership are checked by applyRequest before entering here.
params ["_action","_actor",["_target",objNull]];
if (!isServer || {isRemoteExecuted} || {!alive _actor}) exitWith {""};
private _c=AFW_state get "overdue";
private _stage=_c get "stage";
private _roster=_c get "people";
private _note={
    params ["_next","_line"];
    _c set ["stage",_next];
    (_c get "reports") pushBack _line;
    diag_log format ["[AFW] NAS-COL-01 | %1 -> %2 | %3",_stage,_next,_line];
    _line
};
if (_action in ["take","delegate","recover"]) exitWith {
    if (_actor distance mapX>7 || {!isNull objectParent _actor}) exitWith {"Speak to the HQ contracts desk."};
    if (AFW_state get "active"!="" || {count ((AFW_state get "campaign") get "active")>0} ||
        {(AFW_state get "priorities") getOrDefault ["field",""]!=""}) exitWith {"Finish your current contract first."};
    if (_action=="recover") exitWith {
        if (_stage!="closed" || {_c get "receipt"!="people"}) exitWith {""};
        ["recovery","Ema: Bring NAS 14 from its last recorded position back to the collection book."] call _note
    };
    if !(_stage in ["offered","delegated"]) exitWith {""};
    if (_action=="delegate") exitWith {
        if (_stage!="offered") exitWith {""};
        _c set ["station","waiting"];
        ["delegated","Ema: I have called La Rochelle. The duty officers will check our signed stop when free."] call _note
    };
    if (_c get "station"=="checked") exitWith {["search","Ema: The station confirmed the mechanics' refuge. Look there for Miri and NAS 14."] call _note};
    ["clerk",(call AFW_fnc_overdueView) # 9] call _note
};
if (_action=="checkSlip" && {_stage in ["clerk","witness"]}) exitWith {
    if (_c get "station"=="checked") exitWith {["search","Station copy: Miri signed for the mechanics' refuge. Her return has not been confirmed."] call _note};
    _c set ["station","waiting"];"Station: Request received. We will read you the filed stop when the duty crew is free. You can leave the workshop approach."
};
private _role=_target getVariable ["AFW_collectionRole",""];
if (isNull _target || {!alive _target} || {_actor distance _target>8} || {!isNull objectParent _actor} ||
    {AFW_overdueObjects getOrDefault [_role,objNull]!=_target}) exitWith {"Approach the named person or the signed collection book."};
if (_action=="checkMiri" && {_role=="mechanic"} && {_stage=="search"}) exitWith {
    private _line="Miri Varo: I'm here with the collection van. Come back when you're ready to take me home. I'll wait here.";
    (_c get "reports") pushBackUnique _line;_line
};
if (_action=="spares" && {_role=="mechanic"}) exitWith {["workshopDeliver",_actor,false,_target] call AFW_fnc_priorityRequest};
if (_action=="ask" && {_role=="clerk"} && {_stage=="clerk"}) exitWith {
    if !((call AFW_fnc_overdueView) # 8) exitWith {(call AFW_fnc_overdueView) # 9};
    ["witness","Ema: Miri Varo signed out NAS 14 for a parts collection. Ask Niko about the van. He works here by day and stays at the mechanics' refuge after closing. My book has the delivery address."] call _note
};
if (_action=="book" && {_role=="book"} && {_stage in ["clerk","witness"]}) exitWith {
    ["search","Collection book, signed M. Varo: NAS 14, parts collection at Nasua mechanics' refuge. No return signature."] call _note
};
if (_action=="ask" && {_role=="resident"} && {_stage=="witness"}) exitWith {
    if (((AFW_state get "momeaReceipt") param [1,""])=="danger") exitWith {
        private _line="Niko: After what happened at Momea I will give my statement to the station. Ema keeps the signed book at Nasua workshop.";
        if (_c get "station"=="") then {_c set ["station","waiting"];["witness",_line] call _note};
        _line
    };
    ["search","Niko: I saw NAS 14 on the road to the mechanics' refuge on my way to work. I couldn't see who was inside."] call _note
};
private _van=AFW_overdueObjects getOrDefault ["van",objNull];
if (_role=="mechanic" && {_action in ["walk","drive"]} && {_stage in ["search","drive","walk"]} && {_stage!=_action}) exitWith {
    if (_action=="drive" && {!canMove _van || {_van distance _target>22} || {_van emptyPositions "cargo"<1}}) exitWith {"Miri: I can't board NAS 14 here. Let's go on foot."};
    if (_action=="walk") then {
        unassignVehicle _target; moveOut _target;
        if (alive _van) then {_c set ["lastSeen",getPosATL _van]};
    } else {
        _van lock 0; _target assignAsCargo _van; _target moveInCargo _van;
    };
    if (_action=="drive" && {objectParent _target!=_van}) exitWith {"Miri: I couldn't board. Bring the van closer or walk with me."};
    [_action,["Miri: I'm safe. Walk with me to Ema's desk. Leave the van here for collection.","Miri: I'm aboard. Drive us back to Ema's workshop desk."] select (_action=="drive")] call _note
};
if (_action=="fuel" && {_role=="book"} && {_c get "receipt"=="both"} && {!(_c getOrDefault ["issued",false])}) exitWith {
    private _eligible=(nearestObjects [_target,["Car"],16]) select {alive _x && {_x!=_van} && {fuel _x<0.98} && {isNull driver _x}};
    if (_eligible isEqualTo []) exitWith {"Park your vehicle within 16 m of the book, switch off and get out. It must need fuel."};
    private _vehicle=_eligible # 0;
    _c set ["issued",true];
    if (local _vehicle) then {_vehicle setFuel 1} else {[_vehicle] remoteExecCall ["AFW_fnc_clinicRefill",owner _vehicle]};
    ["closed","Workshop book: The reserve from NAS 14 was issued. No refill remains."] call _note
};
if (_action=="read" && {_role in ["book","clerk","mechanic"]}) exitWith {
    (call AFW_fnc_workshopDesk) # 1
};
"That entry in the collection book has changed."
