// Normal tick and the surveyed movement sampling boundary share the same clock.
if (!isServer || {isRemoteExecuted}) exitWith {};
private _kit=AFW_state get "fieldKit";
if (count _this>=4) exitWith {
    params ["_before","_now","_event","_category",["_observed",objNull]];
    if (_kit get "state"!="deployed" || {_before distance2D _now<1} || {fog>=0.65} || {sunOrMoon<0.25}) exitWith {};
    private _loc=_kit get "position";
    if (_loc distance2D _now>110 || {_loc distance2D _now<2}) exitWith {};
    private _angle=(_loc getDir _now)-(_kit get "heading");
    if (cos _angle<0.64) exitWith {};
    private _lens=ATLToASL (_loc vectorAdd [0,0,_kit getOrDefault ["lensHeight",0.9]]);private _subject=ATLToASL (_now vectorAdd [0,0,1.5]);
    if (terrainIntersectASL [_lens,_subject] || {([AFW_shiftLocal getOrDefault ["camera",objNull],"VIEW",_observed] checkVisibility [_lens,_subject])<0.38}) exitWith {};
    private _direction=["north","north-east","east","south-east","south","south-west","west","north-west"] # ((round ((_before getDir _now)/45)) mod 8);
    ["cam-"+_event,"Field camera 01",_now,format ["One %1 moving %2. Occupants and destination unknown.",_category,_direction]] call AFW_fnc_fieldIntel;
};
params ["_visitors"];
if (_visitors isEqualTo []) exitWith {};
private _cam=AFW_shiftLocal getOrDefault ["camera",objNull];
if (!isNull _cam && {!alive _cam}) then {_kit set ["state","broken"]};
if (_kit get "state"=="deployed") then {
    private _loc=_kit get "position";private _near=_visitors findIf {_x distance2D _loc<300}>=0;
    if (_near && {isNull _cam}) then {
        private _stand=createVehicle ["Land_CampingTable_small_F",_loc,[],0,"CAN_COLLIDE"];
        _stand setDir (_kit get "heading");_stand enableSimulationGlobal false;
        private _top=((boundingBoxReal _stand) # 1) # 2;
        _cam=createVehicle ["Land_HandyCam_F",_loc,[],0,"CAN_COLLIDE"];
        _cam attachTo [_stand,[0,0,_top+0.07]];_cam setDir 0;
        _kit set ["lensHeight",((getPosATL _cam) # 2)+0.08];
        AFW_shiftLocal set ["camera",_cam];AFW_shiftLocal set ["stand",_stand];
    };
    if (!_near && {!isNull _cam}) then {deleteVehicle _cam;deleteVehicle (AFW_shiftLocal getOrDefault ["stand",objNull]);AFW_shiftLocal deleteAt "stand";AFW_shiftLocal deleteAt "camera"};
};
[_visitors] call AFW_fnc_reliefTick;
[_visitors] call AFW_fnc_freePolice;
{
    _x params ["_key","_object","_category","_phase"];
    if (isNull _object) then {AFW_shiftLocal deleteAt _key;continue};
    private _now=getPosATL _object;
    private _last=AFW_shiftLocal getOrDefault [_key,[_object,_now]];
    private _before=if ((_last # 0)==_object) then {_last # 1} else {_now};
    if (_before distance2D _now>2) then {[_before,_now,_key+_phase,_category,_object] call AFW_fnc_freeWorld};
    AFW_shiftLocal set [_key,[_object,_now]];
} forEach [["duty-car",AFW_objects getOrDefault [AFW_profile get "carId",objNull],"marked police car",AFW_state get "dutyCase"],
    ["liaison-car",AFW_serviceObjects getOrDefault ["clinicCar",objNull],"light utility vehicle","district"]];
private _s=AFW_state get "shift";
if (_s getOrDefault ["phase",""]=="closed" && {"position" in _s}) then {
    private _pos=_s get "position";private _truck=AFW_shiftLocal getOrDefault ["truck",objNull];
    private _near=_visitors findIf {_x distance2D _pos<330}>=0;
    if (_near && {isNull _truck}) then {
        _truck=createVehicle ["B_Truck_01_transport_F",_pos,[],0,"NONE"];_truck setDir (_s get "heading");_truck setPlateNumber "LR 17";_truck lock 2;_truck setDamage (_s get "damage");
        if !(_s get "mobile") then {_truck setHitPointDamage ["HitEngine",1]};
        AFW_shiftLocal set ["truck",_truck];
    };
    if (!_near && {!isNull _truck}) then {call AFW_fnc_fieldSnapshot;deleteVehicle _truck;AFW_shiftLocal deleteAt "truck"};
};
