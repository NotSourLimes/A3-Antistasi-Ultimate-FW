// Called locally by the authenticated field action. No case record leaves the server.
params ["_verb","_id","_actor","_uid"];
if (!isServer || {isRemoteExecuted} || {!(_id in ["MOM","NAS"])}) exitWith {""};
private _rec=(AFW_state get "loanBook") getOrDefault [_id,createHashMap];
if (count _rec==0 || {!isNull objectParent _actor}) exitWith {"Come over on foot."};
private _owner=if (_id=="MOM") then {AFW_objects getOrDefault ["MOM-SHOP-01",objNull]} else {AFW_overdueObjects getOrDefault ["clerk",objNull]};
private _neighbour=if (_id=="MOM") then {AFW_objects getOrDefault ["MOM-CARE-01",objNull]} else {AFW_overdueObjects getOrDefault ["resident",objNull]};
private _near={params ["_person"];alive _person && {lifeState _person!="INCAPACITATED"} && {_actor distance _person<9}};
private _status=_rec get "case";
private _open=_status in ["witnessed","queued","assigned","desk"];
private _quad=AFW_shiftLocal getOrDefault [_id,objNull];
private _returned=if (isNull _quad) then {(_rec get "position") distance2D (_rec get "home")<20 && {_rec get "damage"<1} && {_rec get "last"==""}} else {alive _quad && {crew _quad isEqualTo []} && {_quad distance2D (_rec get "home")<20}};
private _idCase="LOAN-"+(_rec getOrDefault ["suffix",_id]);
if (_verb=="neighbour") exitWith {
    if !([_neighbour] call _near) exitWith {"Walk over to the witness."};
    if !("neighbour" in (_rec getOrDefault ["accounts",createHashMap])) exitWith {"I didn't see anyone take it."};
    if (_id=="MOM") then {"Lina: I saw a quad leave. I couldn't see who drove it. I rang because the clinic needs that stand kept clear."} else {"Niko: A quad went by. I couldn't tell you who was on it. That's all I saw, so I didn't ring."}
};
if (_verb in ["station","resolve"]) exitWith {
    private _crew=["police"] call AFW_fnc_groupUnits;
    if (_crew findIf {[_x] call _near}<0) exitWith {"Speak to Teva or Rua in person."};
    if (_verb=="station") exitWith {switch (_status) do {
        case "queued":{"The call is waiting for our duty car. You can bring back the quad or show a dated loan slip."};
        case "assigned":{"We have the call and are checking the stand."};
        case "desk":{if (_rec getOrDefault ["visited",false]) then {"We visited the stand. Has the quad been returned?"} else {"The car could not reach the stand. We can still check the loan slip here."}};
        case "closed":{"That enquiry is closed."}; default {"There is no call on our desk for that stand."}
    }};
    if !(_status in ["queued","assigned","desk"]) exitWith {"There is no open call on our desk for that stand."};
    private _slip=_rec getOrDefault ["eventSlip",[]];
    private _verified=(_slip param [0,""])==_uid && {_rec get "permit"==_uid} && {_rec getOrDefault ["subject",""] in ["",_uid]};
    if (!_verified && {!_returned}) exitWith {"We need the quad back at its own stand, or the borrower's original loan slip."};
    private _basis=if (_verified) then {"The dated loan slip checks out. The departure was authorised."} else {"The quad is back at its stand. We have recorded its return."};
    (AFW_state get "stationArchive") set [_idCase,[(_rec get "accounts") call AFW_fnc_cloneSave,+date,_basis]];
    _rec set ["case","closed"];_rec set ["clarified",_basis];
    if (_returned) then {_rec set ["permit",""];_rec set ["slip",[]];if (!isNull _quad) then {_quad setVariable ["ownerX","",true]}};
    if (AFW_state get "dutyCase"==_idCase && {AFW_state get "duty" in ["outbound","delayed-outbound","attending"]}) then {AFW_state set ["duty","returning"];AFW_state set ["dutyMotion",[[],0]]};
    diag_log format ["[AFW] Private station closure %1 | %2",_idCase,_basis];_basis
};
if !([_owner] call _near) exitWith {"Speak to the owner at the stand."};
private _name=_rec get "name";
if (_verb=="checkStand") exitWith {
    if (_open) exitWith {"The enquiry is still open. Speak to the duty crew with the quad returned or your loan slip."};
    if (!_returned) exitWith {"Park my quad back at its stand and get off. Then come and see me."};
    _rec set ["checkIn",false];_rec set ["permit",""];_rec set ["slip",[]];if (!isNull _quad) then {_quad setVariable ["ownerX","",true]};
    format ["%1: There's my quad. We're square. Ask me about the road.",_name]
};
if (_verb=="keys") exitWith {
    if (_open || {_rec getOrDefault ["checkIn",false]}) exitWith {"Let's account for the quad first. Bring it back, check with the station and come see me."};
    if (_rec get "permit"!="" && {_rec get "permit"!=_uid}) exitWith {"The quad is already on loan."};
    if (_rec get "permit"=="") then {_rec set ["slip",[_uid,+date,mapGridPosition _owner]]};
    _rec set ["permit",_uid];if (!isNull _quad) then {_quad setVariable ["ownerX",_uid,true]};
    "You have the owner's permission to drive this quad. Keep the dated loan slip."
};
if (_verb!="askRoad") exitWith {""};
private _call=(AFW_state get "overdue") getOrDefault ["deskCall",[]];
if (_id=="NAS" && {_call isNotEqualTo []} && {_call # 0 in ["soldiers","contact"]} && {(AFW_state get "fieldClock")-(_call # 1)<=75}) exitWith {_call # 3};
if (_rec getOrDefault ["checkIn",false]) exitWith {
    format ["%1: I need that quad for work. Park it at my stand, settle the call with the duty crew, then check it over with me.",_name]
};
private _memory=_rec getOrDefault ["roadMemory",[]];
if (_memory isEqualTo []) exitWith {
    private _last=(AFW_state get "overdue") getOrDefault ["lastDeskReport",""];
    private _report=(AFW_state get "fieldReports") getOrDefault [_last,[]];
    if (_id=="NAS" && {_report isNotEqualTo []}) exitWith {
        private _when=_report # 1;
        format ["My last call was %1/%2 at %3. %4",_when # 2,_when # 1,[_when # 3+(_when # 4)/60,"HH:MM"] call BIS_fnc_timeToString,_report # 3]
    };
    private _run=AFW_state getOrDefault ["serviceRun",createHashMap];
    if (_id=="MOM" && {_run getOrDefault ["witness",""]!=""}) then {_run set ["witnessShared",true];_run get "witness"} else {format ["%1: It's been quiet here. I haven't seen anything I can tell you about.",_name]}
};
_memory params ["_event","_when","_grid","_account"];
private _key="told/"+_event;
private _reports=AFW_state get "fieldReports";
if !(_event in _reports || {_key in _reports}) then {
    _reports set [_key,["Roadside resident",+_when,_grid,_account,[],+date,_memory # 6]];
    diag_log format ["[AFW] Direct conversation %1 | recipient PMC | original %2 | delivered %3",_event,_when,date];
};
_account
