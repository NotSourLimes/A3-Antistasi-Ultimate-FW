// A standing road detail uses two regular post seats. The yard defenders keep their own roster.
params ["_players"];
if (!isServer || {isRemoteExecuted} || {_players isEqualTo []}) exitWith {};
private _p=AFW_state get "priorities";
if (count _p==0) exitWith {};
private _road=AFW_state get "roadDuty";
private _district=((AFW_state get "campaign") get "districts") get "north";
if (count _road==0) then {
    if (_district get "status"!="operating" || {_p get "choice"!=""}) exitWith {};
    private _site=AFW_priorityRoadStops getOrDefault [AFW_profile get "roadDutyStop",[]];
    if (_site isEqualTo [] || {surfaceIsWater _site}) exitWith {};
    private _op=createHashMapFromArray [["id","NAS-ROAD-01"],["district","north"],["enemyDuty","post"],["enemy",[]],["actors",createHashMap]];
    private _ids=[_op,"reserve",2,AFW_roadObjects] call AFW_fnc_campaignDuty;
    if (count _ids!=2) exitWith {};
    {
        private _class=["B_T_Soldier_TL_F","B_T_Soldier_F"] # _forEachIndex;
        private _pos=_site getPos [8,[75,250] # _forEachIndex];
        (_op get "actors") set [_x,[_class,"enemy",_pos,90,0,true]];
    } forEach _ids;
    _op set ["site",+_site];_op set ["control","held"];_op set ["plan",""];_op set ["reports",[]];_op set ["booking",false];
    AFW_state set ["roadDuty",_op]; _road=_op;
};
if (count _road==0 || {_road getOrDefault ["released",false]}) exitWith {};
private _site=_road get "site";
private _near=_players findIf {_x distance2D _site<240}>=0;
private _handed=_district get "status"!="operating";
private _otherRun=_p get "choice"!="" && {_p get "destination"!="yard" || {_p get "yard"=="received"}};
private _held=_road get "control"=="held";
if (_held && {_near} && {!_handed && {!_otherRun}}) then {
    [_road,true,AFW_roadObjects,AFW_roadGroups] call AFW_fnc_campaignActors;
};
[_road,false,AFW_roadObjects,AFW_roadGroups] call AFW_fnc_campaignActors;
private _states=values (_road get "actors");
private _effective=_states select {_x # 5 && {_x # 4<0.85}};
private _grp=AFW_roadGroups getOrDefault ["enemy",grpNull];
private _postPos=(AFW_campaignWorld # 0) # 4;
if ((_handed || {_otherRun} || {count _effective<2} || {!_held}) && {!isNull _grp} && {local _grp} && {!(_grp getVariable ["AFW_returning",false])}) then {
    _grp setVariable ["AFW_returning",true];
    _grp move _postPos;
};
if (_held) then {
    private _present=_effective findIf {(_x # 2) distance2D _site<60}>=0;
    if (_handed || {_otherRun} || {!_present}) then {
        private _control=if (_otherRun && {!_handed}) then {"stood down"} else {"open"};
        private _line=if (_handed) then {"The district post has recalled its detail. The workshop approach is released."} else {
            if (_otherRun) then {"The workshop no longer needs this trip. The detail was recalled."} else {"Nasua workshop: The road detail has left the turning. Sela can release the booked spares run when her crew is free."}
        };
        _road set ["control",_control];
        (_road get "reports") pushBack _line;
        if (AFW_state get "active"=="road") then {AFW_state set ["active",""]};
        _road set ["plan",""];
        diag_log format ["[AFW] NAS-ROAD-01 | %1 | %2",_control,_line];
    };
};
if (_road get "control"=="held") exitWith {};
// Let a visible surviving group walk back. Keep its roster ticket until handover.
private _watched=(values AFW_roadObjects) findIf {
    private _unit=_x;
    alive _unit && {_unit distance2D _postPos>35} && {_players findIf {_x distance2D _unit<240}>=0}
}>=0;
if (_watched) exitWith {};
[_road,"returned",0,AFW_roadObjects] call AFW_fnc_campaignDuty;
if (_road get "control"=="stood down") then {
    private _post=_district get "post";
    {private _entry=_post get _x;if (_entry # 0=="fit" && {_entry # 2==""}) then {_entry set [2,"post"]}} forEach (_road get "enemy");
};
{if (!isNull _y) then {deleteVehicle _y}} forEach AFW_roadObjects;
if (!isNull _grp && {local _grp}) then {deleteGroup _grp};
AFW_roadObjects=createHashMap;
AFW_roadGroups=createHashMap;
_road set ["released",true];
