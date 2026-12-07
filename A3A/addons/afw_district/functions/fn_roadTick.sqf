// Cover a due relief movement. The post owns both seats until the survivors return.
params ["_players"];
if (!isServer || {isRemoteExecuted} || {_players isEqualTo []} || {count (AFW_state get "priorities")==0}) exitWith {};
private _road=AFW_state get "roadDuty";
private _district=((AFW_state get "campaign") get "districts") get "north";
private _post=_district get "post";
private _shift=AFW_state get "shift";
private _phase=_shift getOrDefault ["phase","waiting"];
private _ticket=_shift getOrDefault ["ticket","LR-RELIEF-01"];
private _clock=AFW_state get "fieldClock";
private _operating=_district get "status"=="operating";

if (count _road==0 || {_road getOrDefault ["released",false]}) then {
    // The first relief desk reviews at 95. Cover is due shortly before that review.
    private _due=(_phase=="waiting" && {_shift getOrDefault ["clock",0]>=45}) ||
        {_phase=="outbound" && {_shift getOrDefault ["order","relief"]=="relief"}};
    if (!_operating || {!_due} || {_road getOrDefault ["coverTicket",""]==_ticket} ||
        {_road getOrDefault ["released",false] && {!("coverTicket" in _road) && {_ticket=="LR-RELIEF-01"}}}) exitWith {};
    private _crew={_x # 0=="fit" && {_x # 2==""}} count values _post;
    private _onWatch={_x # 0=="fit" && {_x # 2 in ["NAS-WATCH","NAS-PATROL"]}} count values _post;
    if (_onWatch>=2 || {_phase=="waiting" && {_crew<2}}) exitWith {};
    private _site=AFW_priorityRoadStops getOrDefault [AFW_profile get "roadDutyStop",[]];
    if (_site isEqualTo [] || {surfaceIsWater _site}) exitWith {};
    private _id=if (_ticket=="LR-RELIEF-01") then {"NAS-ROAD-01"} else {"NAS-ROAD/"+_ticket};
    private _op=createHashMapFromArray [["id",_id],["district","north"],["enemyDuty","post"],["enemy",[]],["actors",createHashMap]];
    private _ids=[_op,"reserve",2,AFW_roadObjects] call AFW_fnc_campaignDuty;
    if (count _ids!=2) exitWith {};
    {
        (_op get "actors") set [_x,[["B_T_Soldier_TL_F","B_T_Soldier_F"] # _forEachIndex,"enemy",_site getPos [8,[75,250] # _forEachIndex],90,0,true]];
    } forEach _ids;
    {_op set _x} forEach [["site",+_site],["control","held"],["plan",""],["reports",_road getOrDefault ["reports",[]]],["booking",_road getOrDefault ["booking",false]],["coverTicket",_ticket],["coverStart",_clock]];
    _road=_op; AFW_state set ["roadDuty",_road];
    diag_log format ["[AFW R22] Cover ordered | %1 | %2 | due relief %3 | tick %4",_id,_ids,_ticket,_clock];
};
if (count _road==0 || {_road getOrDefault ["released",false]}) exitWith {};
// Adopt older held and returning details in place. Their IDs and positions already own the ticket.
private _cover=_road getOrDefault ["coverTicket",_ticket,true];
private _start=_road getOrDefault ["coverStart",_clock,true];
private _site=_road get "site";
private _base=(AFW_campaignWorld # 0) # 4;
private _actors=_road get "actors";
private _seen=(values _actors) findIf {private _r=_x; _r # 5 && {_players findIf {_x distance2D (_r # 2)<240}>=0}}>=0;
if (_seen) then {[_road,true,AFW_roadObjects,AFW_roadGroups] call AFW_fnc_campaignActors};
[_road,false,AFW_roadObjects,AFW_roadGroups] call AFW_fnc_campaignActors;
private _reason=_road getOrDefault ["recall",""];
if (_reason=="") then {
    _reason=switch true do {
        case (!_operating): {"post handed over"};
        case (_road get "control"!="held"): {"previous stand-down"};
        case (({_x # 5 && {_x # 4<0.46}} count values _actors)<2): {"pair unavailable"};
        case (_ticket!=_cover || {_phase in ["contact","return","hold","patrol","closed"]} || {_shift getOrDefault ["order","relief"]!="relief"}): {"movement passed or cancelled"};
        case (_clock-_start>=240): {"cover window ended"};
        default {""};
    };
    if (_reason!="") then {
        _road set ["recall",_reason];
        diag_log format ["[AFW R22] Cover recalled | %1 | %2 | tick %3 | %4",_cover,_reason,_clock,values _actors apply {_x # 2}];
    };
};
if (_reason=="") exitWith {};
// Once all visitors are well outside the representation radius, hand the last native
// positions back to the virtual walkers. Subsequent visitors stream those same records.
private _inView=(values AFW_roadObjects) findIf {
    private _unit=_x;_players findIf {_x distance2D _unit<320 ||
        {_x distance2D _unit<viewDistance && {([_x,"VIEW",_unit] checkVisibility [eyePos _x,aimPos _unit])>0.25}}}>=0
}>=0;
if (!_inView && {count AFW_roadObjects>0}) then {
    {deleteVehicle _y} forEach AFW_roadObjects;AFW_roadObjects=createHashMap;
    private _oldGroup=AFW_roadGroups getOrDefault ["enemy",grpNull];if (!isNull _oldGroup) then {deleteGroup _oldGroup};
    AFW_roadGroups=createHashMap;
};
private _group=AFW_roadGroups getOrDefault ["enemy",grpNull];
if (!isNull _group && {local _group} && {!(_group getVariable ["AFW_returning",false])}) then {
    _group setVariable ["AFW_returning",true];_group move _base;
};
// Virtual survivors walk just one existing district interval. Live AI retain movement and combat.
{
    if (_y # 5 && {isNull (AFW_roadObjects getOrDefault [_x,objNull])}) then {
        private _pos=_y # 2;_y set [2,_pos getPos [3 min (_pos distance2D _base),_pos getDir _base]];
    };
} forEach _actors;
if (_road get "control"=="held" && {(values _actors) findIf {_x # 5 && {(_x # 2) distance2D _site<60}}<0}) then {
    _road set ["control","open"];_road set ["plan",""];
    if (AFW_state get "active"=="road") then {AFW_state set ["active",""]};
    diag_log format ["[AFW R22] Turning vacated | %1 | tick %2",_cover,_clock];
};
if ((values _actors) findIf {_x # 5 && {(_x # 2) distance2D _base>35}}>=0) exitWith {};
[_road,"returned",0,AFW_roadObjects] call AFW_fnc_campaignDuty;
if (_operating) then {
    {private _r=_post get _x;if (_r # 0=="fit" && {_r # 2==""}) then {_r set [2,"post"]}} forEach (_road get "enemy");
};
{if (!isNull _y) then {deleteVehicle _y}} forEach AFW_roadObjects;
if (!isNull _group && {local _group}) then {deleteGroup _group};
AFW_roadObjects=createHashMap;AFW_roadGroups=createHashMap;
_road set ["released",true];
diag_log format ["[AFW R22] Cover accounted | %1 | %2 | post %3 | tick %4",_cover,_reason,(_road get "enemy") apply {[_x,_post get _x]},_clock];
