// Normal tick and the surveyed movement sampling boundary share the same clock.
if (!isServer || {isRemoteExecuted}) exitWith {};
private _kit=AFW_state get "fieldKit";
params ["_visitors"];
if (_visitors isEqualTo []) exitWith {};
AFW_state set ["fieldClock",(AFW_state getOrDefault ["fieldClock",0])+1];
["tick",objNull,_visitors] call AFW_fnc_balloonDuty;
call AFW_fnc_watchReview;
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
    [_key+_phase,_category,if (isNull _object) then {[]} else {getPosATL _object},_object] call AFW_fnc_cameraSample;
} forEach [["duty-car",AFW_objects getOrDefault [AFW_profile get "carId",objNull],"marked police car",(AFW_state get "dutyCase")+"/"+(AFW_state get "duty")],
    ["liaison-car",AFW_serviceObjects getOrDefault ["clinicCar",objNull],"light utility vehicle",(AFW_state get "priorities") getOrDefault ["motor","district"]]];
private _s=AFW_state get "shift";
if (_s getOrDefault ["phase",""]=="closed" && {"position" in _s}) then {
    private _pos=_s get "position";private _truck=AFW_shiftLocal getOrDefault ["truck",objNull];
    private _near=_visitors findIf {_x distance2D _pos<330}>=0;
    if (_near && {isNull _truck}) then {
        _truck=createVehicle ["B_Truck_01_transport_F",_pos,[],0,"NONE"];_truck setDir (_s get "heading");_truck setPlateNumber "LR 17";_truck setVariable ["AFW_actorId","LR-RELIEF-01",true];_truck lock 2;_truck setFuel (_s get "fuel");
        private _hits=_s getOrDefault ["hits",[[],[]]];
        {_truck setHitPointDamage [_x,(_hits # 1) # _forEachIndex]} forEach (_hits # 0);_truck setDamage (_s get "damage");
        if !(_s get "mobile") then {_truck setHitPointDamage ["HitEngine",1]};
        AFW_shiftLocal set ["truck",_truck];
    };
    if (!_near && {!isNull _truck}) then {call AFW_fnc_fieldSnapshot;deleteVehicle _truck;AFW_shiftLocal deleteAt "truck"};
};
