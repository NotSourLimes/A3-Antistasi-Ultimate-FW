params ["_players"];
private _campaign = AFW_state get "campaign";
private _teams = _campaign get "teams";
private _districts = _campaign get "districts";
private _objects = AFW_campaignObjects;
private _south = (AFW_campaignWorld # 1);
private _coOp = (_south # 5) get "meeting";
private _assembly = _campaign get "assembly";
private _near = {
    params ["_pos",["_radius",170]];
    _players findIf {_x distance2D _pos < _radius} >= 0
};
private _desk = {
    params ["_key","_pos","_label","_open"];
    private _current = _objects getOrDefault [_key,[]];
    if (_current isEqualTo [] && {!([_pos] call _near)}) exitWith {};
    if (_current isNotEqualTo [] && {_current # 0 isEqualTo _open}) exitWith {};
    if (_current isNotEqualTo []) then { { deleteVehicle _x } forEach (_current # 1) };
    private _furniture = if (_open) then {"Land_CampingTable_small_F"} else {"Land_PaperBox_closed_F"};
    private _anchor = _pos findEmptyPosition [2,10,_furniture];
    if (_anchor isEqualTo []) then { _anchor = _pos };
    private _table = createVehicle [_furniture,_anchor,[],0,"CAN_COLLIDE"];
    private _props = [_table];
    if (_open) then {
        private _point = _anchor getPos [3,100];
        private _group = createGroup [civilian,true];
        private _clerk = _group createUnit ["C_Man_casual_4_F_tanoan",_point,[],0,"CAN_COLLIDE"];
        _clerk setName _label;
        if (_key find "post-" == 0) then {
            removeAllWeapons _clerk; _clerk forceAddUniform "U_C_Journalist"; _clerk addHeadgear "H_Cap_tan";
            _clerk setVariable ["AFW_postClerk",_label,true];
            if (_key == "post-east") then {_clerk setName "Litia"; _clerk setVariable ["AFW_clerkName","Litia",true]};
        };
        doStop _clerk;
        _clerk enableDynamicSimulation true;
        _props pushBack _clerk;
    };
    _objects set [_key,[_open,_props]];
};
if ([_coOp] call _near && {!("co-op-contact" in _objects)}) then {
    private _meeting = _coOp findEmptyPosition [1,10,"C_Man_casual_2_F_tanoan"];
    if (_meeting isEqualTo []) then { _meeting = _coOp };
    private _group = createGroup [civilian,true];
    private _mere = _group createUnit ["C_Man_casual_2_F_tanoan",_meeting,[],0,"CAN_COLLIDE"];
    _mere setName "Mere Katoa";
    _mere setVariable ["AFW_conversation","lami",true];
    _mere enableDynamicSimulation true;
    doStop _mere;
    _objects set ["co-op-contact",_mere];
};
{
    _x params ["_id","_name","_places","","_post"];
    private _d = _districts get _id;
    ["post-" + _id,_post,_d get "successor",_d get "status" == "civilian handover"] call _desk;
    {
        _x params ["_town","_label","","","_pos"];
        private _covered = (keys _teams) findIf {
            private _t = _teams get _x;
            _t # 0 == _id && {_t # 1 == _town} && {_t # 2 == ""}
        } >= 0;
        private _state = ((_d get "towns") get _town) get "status";
        private _operation = ((_campaign get "closed") getOrDefault [_id + "-recovery",[]]) param [3,""];
        private _opened = _covered && {_state == "staffed"} || {((_d get "towns") get _town) get "service" == "civic depot"} ||
            {_forEachIndex == 0 && {_operation in ["crew only","crew and vehicle"]}};
        ["desk-" + _town,_pos,_label + " civic liaison",_opened] call _desk;
    } forEach _places;
} forEach AFW_campaignWorld;
if (_assembly get "status" in ["called","mandate","postponed"]) then {
    ["island-hall",call AFW_fnc_assemblySite,"Island Assembly registrar",_assembly get "status" != "postponed"] call _desk;
};

{
    private _vehicle = _objects getOrDefault [_x,objNull];
    if (isNull _vehicle && {!(_x in _objects)} && {_y # 4} && {[(_y # 0),200] call _near}) then {
        private _pos = _y # 0;
        private _clear = _pos findEmptyPosition [0,8,"C_Offroad_01_F"];
        if (_clear isNotEqualTo []) then { _pos = _clear };
        _vehicle = createVehicle ["C_Offroad_01_F",_pos,[],0,"NONE"];
        _vehicle setDir (_y # 1);
        _vehicle setDamage (_y # 2);
        _vehicle setFuel (_y # 3);
        _vehicle setPlateNumber "AFW LAMI";
        _vehicle setVariable ["AFW_campaignActor",_x,true];
        _objects set [_x,_vehicle];
    };
} forEach (_campaign get "assets");
