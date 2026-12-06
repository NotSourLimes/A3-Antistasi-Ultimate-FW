// The Ouméré desk can lend its own team to the shelter. The pump still needs its crew.
params ["_players"];
if (!isServer || {_players isEqualTo []}) exitWith {};
private _c = AFW_state get "campaign";
private _east = (_c get "districts") get "east";
private _teams = _c get "teams";
private _town = (_east get "towns") get "oumere";
private _duty = _east getOrDefault ["shelterRelief",[]];
private _site = (AFW_campaignWorld # 2 # 5) get "refuge";
private _desk = (AFW_campaignWorld # 2 # 5) get "meeting";
if (_duty isEqualTo [] && {_town get "status" == "staffed"} && {
    (((_c get "closed") getOrDefault ["east-depot",[]]) param [3,""]) == "postponed"
}) then {
    private _names = keys _teams; _names sort true;
    private _eligible = _names findIf {(_teams get _x) isEqualTo ["east","oumere",""]};
    if (_eligible >= 0) then {
        private _name = _names # _eligible;
        (_teams get _name) set [2,"east-shelter-relief"];
        _duty = [_name,ceil ((_site distance2D _desk)/2.2),false];
        _east set ["shelterRelief",_duty];
        _c set ["postNews",format ["Ouméré desk: %1 is carrying the emergency fuel cans to Alain's roadside shelter. The pump crew still needs an escort.",_name]];
        ["east",_name,"civic desk","shelter relief",_duty # 1] call AFW_fnc_campaignLog;
    };
};
if (_duty isEqualTo []) exitWith {};
if !(_duty # 2) then {
    private _team = _teams get (_duty # 0);
    if (_team # 2 != "east-shelter-relief") exitWith {};
    _duty set [1,0 max ((_duty # 1)-1)];
    if (_duty # 1 <= 0) then {
        _duty set [2,true]; _team set [2,""];
        _east set ["shelterNotice",format ["Ouméré clinic dispatcher: %1 delivered our emergency fuel cans to the roadside shelter. Ask the depot workers about the pump.",_duty # 0]];
        _c set ["postNews",_east get "shelterNotice"];
        ["east",_duty # 0,"shelter relief","fuel delivered","team released to its desk"] call AFW_fnc_campaignLog;
    };
};
if (_duty # 2 && {!("east-relief-fuel" in AFW_campaignObjects)} && {_players findIf {_x distance2D _site < 150} >= 0}) then {
    private _point = (_site getPos [4,65]) findEmptyPosition [0,7,"Land_CanisterFuel_F"];
    if (_point isNotEqualTo [] && {!surfaceIsWater _point}) then {
        AFW_campaignObjects set ["east-relief-fuel",createVehicle ["Land_CanisterFuel_F",_point,[],0,"CAN_COLLIDE"]];
    };
};
