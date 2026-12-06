// The advertised exercise is available only in a fresh, explicitly named solo slot.
private _campaign = AFW_state get "campaign";
private _north = (AFW_campaignWorld # 0) # 0;
private _momea = (AFW_campaignWorld # 0 # 2 # 0) # 0;
private _nasua = (AFW_campaignWorld # 0 # 2 # 1) # 0;
_campaign set ["practice",true];
{
    _x params ["_town","_id","_family","_delta","_note"];
    [_north,_town,"exercise-" + _id,_family,_delta,"Exercise premise: " + _note] call AFW_fnc_campaignCommit;
} forEach [
    [_momea,"work-order","enquiry",[1,1,0],"Momea's work order was cleared."],
    [_momea,"evening-service","evening service",[0,1,1],"Lina and Toma agreed on the evening counter."],
    [_nasua,"yard","repair",[1,1,0],"A repair agreement paid the yard workers."],
    [_nasua,"service","service supplies",[1,1,0],"The council received its clinic delivery."]
];
private _towns = (((_campaign get "districts") get _north) get "towns");
{
    _x params ["_town","_team"];
    ((_campaign get "teams") get _team) set [0,_north];
    ((_campaign get "teams") get _team) set [1,_town];
    (_towns get _town) set ["status","staffed"];
    (_towns get _town) set ["service","civic desk"];
    (_towns get _town) set ["reason","Exercise premise: " + _team + " has accepted the charter."];
} forEach [[_momea,"Harbour Watch"],[_nasua,"Lantern Liaison"]];
[_north,"","exercise-first-sample","",[0,0,0],"Exercise premise: the two staffed desks passed their first review. Your next field outcome decides the next review."] call AFW_fnc_campaignCommit;
"Exercise staged. Both desks are staffed. Keep their teams home to support the handover, or send one to Lami and accept the gap."
