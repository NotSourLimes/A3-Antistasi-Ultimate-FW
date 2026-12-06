// A clean solo exercise leaves the last depot decision and the mandate to the player.
private _c = AFW_state get "campaign";
private _teams = _c get "teams";
private _districts = _c get "districts";
private _north = AFW_campaignWorld # 0;
private _east = AFW_campaignWorld # 2;
_c set ["practice",true];
{
    _x params ["_district","_place","_team"];
    private _d = _districts get (_district # 0);
    private _t = (_d get "towns") get (_place # 0);
    _t set ["stance",[1,2,1]];
    _t set ["endorsed",["local services","public agreement"]];
    _t set ["status","staffed"];
    _t set ["reason",localize "STR_AFW_R06_EXERCISE_CHARTER"];
    _t set ["service","civic desk"];
    _teams set [_team,[_district # 0,_place # 0,""]];
} forEach [
    [_north,_north # 2 # 0,"Harbour Watch"],
    [_east,_east # 2 # 0,"Lantern Liaison"],
    [_east,_east # 2 # 1,"Island Civic Volunteers"]
];
private _first = _districts get (_north # 0);
_first set ["status","civilian handover"];
_first set ["political",2];
_first set ["successor",(_north # 2 # 0 # 1) + " civic council"];
_first set ["reason",localize "STR_AFW_R06_EXERCISE_NORTH"];
{
    _y set [0,"departed"];
    _y set [2,"exit"];
} forEach (_first get "post");
_first set ["exitMembers",keys (_first get "post")];
private _third = _districts get (_east # 0);
_third set ["political",1];
_third set ["reason",localize "STR_AFW_R06_EXERCISE_EAST"];
_c set ["review",1];
(_c get "applied") set ["island-exercise-premise",1];
(_c get "reports") pushBack [1,"island-exercise-premise",+date,localize "STR_AFW_R06_EXERCISE_READY"];
["island","island-exercise-premise","opening","staged",localize "STR_AFW_R06_EXERCISE_READY"] call AFW_fnc_campaignLog;
localize "STR_AFW_R06_EXERCISE_READY"
