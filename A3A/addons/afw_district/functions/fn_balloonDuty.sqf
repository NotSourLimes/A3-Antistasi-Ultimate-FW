// One serialized district issue. A virtual envelope keeps its battery and its identity.
params ["_action","_actor",["_visitors",[]]];
private _kit=AFW_state get "balloon";
private _state=_kit get "state";
private _anchor=AFW_shiftLocal getOrDefault ["balloonAnchor",objNull];
private _envelope=AFW_shiftLocal getOrDefault ["balloon",objNull];
private _clear={
    private _line=AFW_shiftLocal getOrDefault ["balloonLine",objNull];
    if (!isNull _line) then {ropeDestroy _line};
    {deleteVehicle (AFW_shiftLocal getOrDefault [_x,objNull]);AFW_shiftLocal deleteAt _x} forEach ["balloon","balloonAnchor"];
    AFW_shiftLocal deleteAt "balloonLine";AFW_shiftLocal deleteAt "balloon-lens";
};
if (!isNull _anchor && {!alive _anchor}) then {_state="lost";_kit set ["state",_state];call _clear};
if (_action=="tick") exitWith {
    if !(_state in ["deployed","exhausted"]) exitWith {};
    if (_state=="deployed") then {
        private _left=0 max ((_kit get "remaining")-1);_kit set ["remaining",_left];
        if (_left==0) then {_state="exhausted";_kit set ["state",_state];call _clear;_anchor=objNull};
    };
    private _pos=_kit get "position";
    private _near=_visitors findIf {_x distance2D _pos<430}>=0;
    if (!_near && {!isNull _anchor}) then {call _clear};
    if (_near && {isNull _anchor}) then {
        _anchor=createVehicle ["B_Static_Designator_01_F",_pos,[],0,"CAN_COLLIDE"];
        _anchor setPosATL _pos;_anchor lock 2;_anchor setVariable ["AFW_device","BAL-01",true];
        AFW_shiftLocal set ["balloonAnchor",_anchor];
        _anchor addEventHandler ["Killed",{(AFW_state get "balloon") set ["state","lost"]}];
        if (_state=="exhausted") exitWith {};
        _envelope=createVehicle ["Sign_Sphere100cm_F",_pos,[],0,"CAN_COLLIDE"];
        _envelope attachTo [_anchor,[0,0,16]];_envelope setObjectScale 2;
        private _line=ropeCreate [_anchor,[0,0,0.3],_envelope,[0,0,-0.4],16];
        AFW_shiftLocal set ["balloonAnchor",_anchor];AFW_shiftLocal set ["balloon",_envelope];AFW_shiftLocal set ["balloonLine",_line];
    };
};
private _uid=getPlayerUID _actor;if (_uid=="") then {_uid=netId _actor};
if (_action=="balloonIssue") exitWith {
    if (!([_actor] call AFW_fnc_atSupply) || {!(_state in ["store","spent"])} || {_state=="spent" && {_kit get "holder"!=_uid}}) exitWith {"Check the balloon sign-out at HQ."};
    _kit set ["holder",_uid];_kit set ["state","carried"];_kit set ["remaining",360];
    "Balloon 01 signed out. Use Local actions on dry, open ground. Six minutes of powered observation."
};
if (_action=="balloonPlace") exitWith {
    if (_state!="carried" || {_kit get "holder"!=_uid} || {!isNull objectParent _actor}) exitWith {"The kit holder must dismount."};
    private _p=_actor getPos [2,getDir _actor];
    if (surfaceIsWater _p) exitWith {"Choose a dry anchor site."};
    _kit set ["state","deployed"];_kit set ["position",_p];_kit set ["deployment",(_kit get "deployment")+1];
    "Balloon up. Check the tablet for visible movement on the approach."
};
if (_action=="balloonRecover") exitWith {
    if !(_state in ["deployed","exhausted"] && {_actor distance2D (_kit get "position")<6} && {isNull objectParent _actor}) exitWith {"Approach the tether on foot."};
    call _clear;_kit set ["holder",_uid];_kit set ["state",["carried","spent"] select (_state=="exhausted")];
    ["Balloon recovered. Remaining charge retained.","Flat kit recovered. Recharge at HQ."] select (_state=="exhausted")
};
""
