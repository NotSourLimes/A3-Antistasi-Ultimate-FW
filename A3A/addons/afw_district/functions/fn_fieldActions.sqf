params ["_action","_actor",["_target",objNull]];
if (!isServer || {isRemoteExecuted} || {!alive _actor}) exitWith {""};
if (_action in ["watchHelp","watchReceive"]) exitWith {[_action,_actor,_target] call AFW_fnc_watchAid};
if (_action=="postBook") exitWith {
    private _book=AFW_overdueObjects getOrDefault ["book",objNull];
    if (isNull _book || {_actor distance _book>7} || {!isNull objectParent _actor}) exitWith {"Read the receiving slip on foot at the workshop collection table."};
    private _site=getPosATL _book;
    private _entry=(((AFW_state get "campaign") get "districts") get "north") getOrDefault ["turningLog",[]];
    if (_entry isEqualTo []) exitWith {"Receiving book: No completed relief entry yet."};
    _entry params ["_ticket","_when","_arrived","_patrol"];
    private _text=format ["Nasua receiving book: %1 fit for road watch. %2.",count _arrived,["Paired patrol postponed","Paired patrol committed"] select _patrol];
    ["post-book/"+_ticket,"Nasua receiving book",_site,_text,_when] call AFW_fnc_fieldIntel;
    _text
};
if (_action=="turningLog") exitWith {
    private _s=AFW_state get "shift";
    private _entry=(((AFW_state get "campaign") get "districts") get "north") getOrDefault ["turningLog",[]];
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
    if (_key find "loan-"==0 || {_key find "duty-car">=0} || {_report isEqualTo []} || {!(_report # 0 in ["PMC map note","PMC eyewitness","Tethered balloon 01","Field camera 01","Roadside resident"])}) exitWith {"That entry cannot be shared with Harbour Watch."};
    private _inbox=AFW_state get "watchInbox";
    if (_key in _inbox) exitWith {"Harbour Watch already has that entry."};
    _inbox set [_key,[+_report,AFW_state get "fieldClock",false,+date]];
    "Sent to Harbour Watch. Their next radio check will carry their reply."
};
private _kit=AFW_state get "fieldKit";
if (_action=="cameraIssue") exitWith {
    if (!([_actor] call AFW_fnc_atSupply) || {_kit get "state"!="store"}) exitWith {"Check the field camera sign-out at HQ."};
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
private _parts=_action splitString "-";
if (count _parts!=2) exitWith {""};
[_parts # 0,_parts # 1,_actor,_uid] call AFW_fnc_civilTalk
