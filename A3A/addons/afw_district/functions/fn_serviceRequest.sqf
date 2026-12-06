params ["_actor","_action"];
private _run=AFW_state get "serviceRun";
if (isNull _actor || {!alive _actor} || {count _run == 0}) exitWith {"The district desk is waiting for its first report."};
if (_action == "sighting") exitWith {
    private _truck=AFW_serviceObjects getOrDefault ["vehicle",objNull];
    if (isNull _truck || {_actor distance2D _truck > 180} || {([_actor,"VIEW",_truck] checkVisibility [eyePos _actor,aimPos _truck]) < 0.35}) exitWith {"You need a clear view of the service truck to report it."};
    if (_run get "reported") exitWith {"The desk already acknowledged this sighting."};
    _run set ["reported",true];
    _run set ["fieldNote",format ["PMC field report %1:%2, grid %3. Service vehicle sighted. Lantern Liaison acknowledged the location.",date # 3,date # 4,mapGridPosition _actor]];
    _run get "fieldNote"
};
if (_action in ["clinic","yard"]) exitWith {
    if (_run get "assignment" != "") exitWith {_run getOrDefault ["assignmentNote","Lantern Liaison has departed."]};
    _run set ["priority",_action];
    format ["Sela received your recommendation for %1.",["Nasua workshop cover","Momea clinic transport"] select (_action == "clinic")]
};
""
