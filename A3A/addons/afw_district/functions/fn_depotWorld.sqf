params ["_players"];
private _campaign = AFW_state get "campaign";
private _east = AFW_campaignWorld # 2;
private _sites = _east # 5;
private _id = (_east # 0) + "-depot";
private _start = _sites get "refuge";
private _active = _campaign get "active";
private _receipt = (_campaign get "closed") getOrDefault [_id,[]];
private _result = _receipt param [3,""];
if (_active getOrDefault ["id",""] == _id && {_active get "stage" != "briefed"}) exitWith {};
if (_result == "hall lost") exitWith {};
private _destination = [_start,_sites get "meeting"] select (_result in ["signed","operating"]);
if (_players findIf {_x distance2D _destination < 125} < 0) exitWith {};
private _lead = _id + "-delegate-1";
if (!("depot-shelter-crate" in AFW_campaignObjects)) then {
    private _corner = (_start getPos [6,205]) findEmptyPosition [0,5,"Land_PaperBox_closed_F"];
    if (_corner isNotEqualTo [] && {!surfaceIsWater _corner}) then {
        AFW_campaignObjects set ["depot-shelter-crate", createVehicle ["Land_PaperBox_closed_F",_corner,[],0,"CAN_COLLIDE"]];
    };
};
private _cached = AFW_campaignObjects getOrDefault [_lead,objNull];
if (alive _cached) exitWith {
    if (_result == "") then { _cached setVariable ["AFW_conversation","depot",true] };
};
// Completed operations only recreate living staff at the documented destination.
private _op = createHashMapFromArray [["id",_id],["kind","depot"],["actors",createHashMap]];
if (_result in ["signed","operating","evacuated"]) then {
    private _saved = (_receipt # 6) get "actors";
    {
        if (_y # 1 != "civil") then {continue};
        private _actor = +_y;
        _actor set [2,_destination getPos [3 + count (_op get "actors") * 2,100]];
        (_op get "actors") set [_x,_actor];
    } forEach _saved;
} else {
    [_op,_start] call AFW_fnc_depotCrew;
};
[_op,true] call AFW_fnc_campaignActors;
private _contact = AFW_campaignObjects getOrDefault [_lead,objNull];
if (!alive _contact && {_result in ["signed","operating","evacuated"]}) then {
    _contact = ([_op,"civil"] call AFW_fnc_campaignLiving) param [0,objNull];
};
if (alive _contact) then { _contact setVariable ["AFW_conversation","depot",true] };
