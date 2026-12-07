params ["_action","_actor",["_target",objNull]];
if (!isServer || {isRemoteExecuted} || {!alive _actor}) exitWith {""};
if (_action in ["watchHelp","watchReceive"]) exitWith {[_action,_actor,_target] call AFW_fnc_watchAid};
if (_action=="turningLog") exitWith {
    private _s=AFW_state get "shift";
    private _entry=((((AFW_state get "campaign") get "districts") get "north") getOrDefault ["turningLog",[]];
    if (_entry isEqualTo [] || {isNull _target} || {_target!=AFW_shiftLocal getOrDefault ["truck",objNull]} || {!alive _target} || {_actor distance _target>5} || {!isNull objectParent _actor} || {_s get "phase"!="closed"} || {_entry # 0!=_s getOrDefault ["ticket","LR-RELIEF-01"]}) exitWith {"There is no completed watch entry here."};
    format ["LR 17 duty book, Nasua turning: %1 fit for road watch. %2.",count (_entry # 2),["Paired patrol postponed","Paired patrol went out"] select (_entry # 3)]
};
if (_action=="watchBook") exitWith {
    if (!alive _target || {_target!=AFW_overdueObjects getOrDefault ["clerk",objNull]} || {_actor distance _target>7}) exitWith {""};
    private _reports=AFW_state get "fieldReports";private _ids=(keys _reports) select {_x find "desk/"==0};
    if (_ids isEqualTo []) exitWith {"Ema: Nobody from the Watch has been signed in with a PMC escort."};
    private _sorted=_ids apply {[(_reports get _x) param [6,0],_x]};_sorted sort false;
    "Ema's book: "+((_reports get (_sorted # 0 # 1)) # 3)
};
private _uid=getPlayerUID _actor;if (_uid=="") then {_uid=netId _actor};
if (_action find "balloon"==0) exitWith {[_action,_actor] call AFW_fnc_balloonDuty};
if (_action find "share/"==0) exitWith {
    private _key=_action select [6];private _report=(AFW_state get "fieldReports") getOrDefault [_key,[]];
    if (_key find "duty-car">=0 || {_report isEqualTo []} || {!(_report # 0 in ["PMC map note","PMC eyewitness","Tethered balloon 01","Field camera 01","Roadside resident"])}) exitWith {"That entry cannot be shared with Harbour Watch."};
    private _inbox=AFW_state get "watchInbox";
    if (_key in _inbox) exitWith {"Harbour Watch already has that entry."};
    _inbox set [_key,[+_report,AFW_state get "fieldClock",false,+date]];
    "Sent to Harbour Watch. Their next radio check will carry their reply."
};
private _kit=AFW_state get "fieldKit";
if (_action=="cameraIssue") exitWith {
    if (_actor distance mapX>7 || {_kit get "state"!="store"}) exitWith {"Check the field camera sign-out at HQ."};
    _kit set ["state","carried"];_kit set ["holder",_uid];
    "Camera 01 signed out. At your chosen site face the road and select Set up field camera in Local actions."
};
if (_action=="cameraPlace") exitWith {
    if (_kit get "state"!="carried" || {_kit get "holder"!=_uid} || {!isNull objectParent _actor}) exitWith {"The operator carrying Camera 01 must dismount."};
    private _p=_actor getPos [1.5,getDir _actor];
    if (surfaceIsWater _p) exitWith {"Place the camera on dry ground."};
    _kit set ["deployment",(_kit getOrDefault ["deployment",0])+1];_kit set ["position",_p];_kit set ["heading",getDir _actor];_kit set ["state","deployed"];
    "Camera 01 recording. Sightings appear in the field tablet. Return to collect the camera."
};
if (_action=="cameraRecover") exitWith {
    if !(_kit get "state" in ["deployed","broken"] && {_actor distance2D (_kit get "position")<5}) exitWith {"Approach the camera."};
    private _cam=AFW_shiftLocal getOrDefault ["camera",objNull];private _broken=_kit get "state"=="broken" || {!isNull _cam && {!alive _cam}};
    if (!isNull _cam) then {deleteVehicle _cam};
    deleteVehicle (AFW_shiftLocal getOrDefault ["stand",objNull]);AFW_shiftLocal deleteAt "stand";AFW_shiftLocal deleteAt "camera";
    _kit set ["state",["carried","store"] select _broken];_kit set ["holder",[_uid,""] select _broken];
    ["Camera 01 recovered.","Damaged camera returned to the HQ equipment pool."] select _broken
};
if (_action=="note") exitWith {
    if !(_target isEqualType [] && {count _target in [2,3]} && {_target findIf {!(_x isEqualType 0 && {finite _x})}<0} && {_target # 0>0 && {_target # 1>0 && {_target # 0<worldSize && {_target # 1<worldSize}}}}) exitWith {"Choose a place on the Tanoa map."};
    (AFW_state get "fieldReports") set [format ["hypothesis-%1-%2",_uid,AFW_state get "fieldClock"],["PMC map note",+date,mapGridPosition _target,"Possible next stop. Player hypothesis.",[_target # 0,_target # 1,0]]];
    "Hypothesis marked. The original observations remain in the tablet."
};
if (_action=="convoySight") exitWith {
    private _truck=AFW_shiftLocal getOrDefault ["truck",objNull];
    if (isNull _truck || {!alive _truck} || {_actor distance2D _truck>155} || {fog>0.65} || {([_actor,"VIEW",_truck] checkVisibility [eyePos _actor,aimPos _truck])<0.4}) exitWith {"Get a clear view of the transport first."};
    [if ((AFW_state get "shift") getOrDefault ["serial",1]==1) then {"relief-eyes"} else {"eyes-"+((AFW_state get "shift") get "ticket")},"PMC eyewitness",getPosATL _truck,"An occupation transport is here. Its orders are unknown."] call AFW_fnc_fieldIntel;
    "Sighting filed."
};
private _id=(_action splitString "-") param [1,""];
private _record=(AFW_state get "loanBook") getOrDefault [_id,createHashMap];
if (count _record==0) exitWith {""};
if (_action=="keys-"+_id) exitWith {
    private _owner=if (_id=="MOM") then {AFW_objects getOrDefault [(AFW_profile get "streetIds") # 1,objNull]} else {AFW_overdueObjects getOrDefault ["clerk",objNull]};
    if (!alive _owner || {_actor distance _owner>8} || {!isNull objectParent _actor}) exitWith {"Speak to the owner on foot."};
    if !(_record get "case" in ["","closed"]) exitWith {"The owner has called La Rochelle station. Return the quad to its stand and speak to the duty crew."};
    if (_record get "permit"!="" && {_record get "permit"!=_uid}) exitWith {"The quad is already on loan."};
    _record set ["permit",_uid];private _quad=AFW_shiftLocal getOrDefault [_id,objNull];if (!isNull _quad) then {_quad setVariable ["ownerX",_uid,true]};
    "You have the owner's permission to drive this quad."
};
if (_action=="resolve-"+_id) exitWith {
    private _officer=AFW_objects getOrDefault [AFW_profile get "investigatorId",objNull];
    if (!alive _officer || {_actor distance _officer>9} || {!isNull objectParent _actor}) exitWith {"Speak to the duty officer on foot."};
    if !(_record get "case" in ["queued","assigned","desk"]) exitWith {"There is no open complaint here."};
    if ((_record get "position") distance2D (_record get "home")>20) exitWith {"The owner is waiting for the quad at its original stand."};
    if (AFW_state get "dutyCase"=="LOAN-"+(_record getOrDefault ["suffix",_id]) && {AFW_state get "duty" in ["outbound","delayed-outbound","attending"]}) then {AFW_state set ["duty","returning"];AFW_state set ["dutyMotion",[[],0]]};
    _record set ["case","closed"];_record set ["permit",""];
    private _quad=AFW_shiftLocal getOrDefault [_id,objNull];if (!isNull _quad) then {_quad setVariable ["ownerX","",true]};
    ["loan-closed-"+(_record getOrDefault ["suffix",_id]),"La Rochelle station",_record get "home","Quad accounted for. The owner can lend it again."] call AFW_fnc_fieldIntel;
    "The station has closed the enquiry."
};
""
