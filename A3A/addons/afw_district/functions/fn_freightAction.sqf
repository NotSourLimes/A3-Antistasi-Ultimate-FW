// Shared by the world action and the authenticated request on the server.
params ["_target","_actor",["_requested",""]];
if (isNull _target || {isNull _actor} || {!alive _actor} || {!isNull objectParent _actor} || {_actor distance _target>4}) exitWith {false};
private _role=_target getVariable ["AFW_freightRole",[]];
if (count _role!=2) exitWith {false};
_role params ["_verb","_field"];
if (_requested!="" && {_requested!=_verb}) exitWith {false};
private _collect=_verb=="collect";
private _targets=missionNamespace getVariable ["AFW_freightTargets",[]];
if (_target!=(_targets param [[1,0] select _collect,objNull])) exitWith {false};
if (isServer) exitWith {
    private _p=AFW_state get "priorities";
    private _id=getPlayerUID _actor;
    if (_id=="") then {_id=netId _actor};
    _p get "field"==_field && {if (_collect) then {_p get "leg"=="collect"} else {_p get "leg"=="carry" && {_p get "holder"==_id}}}
};
private _freight=(AFW_board # 1) getOrDefault ["priorities",[]];
count _freight>=10 && {_freight # 1==_field} && {if (_collect) then {_freight # 2=="collect"} else {
    _freight # 2=="carry" && {attachedTo (_targets # 0)==_actor}
}}
