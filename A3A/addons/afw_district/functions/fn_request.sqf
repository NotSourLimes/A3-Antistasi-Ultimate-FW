// remoteExecCall targets the server. Capture the network sender before leaving its scope.
if (!isServer || {isNil "AFW_state"} || {!isRemoteExecuted} ||
    {!(missionNamespace getVariable ["serverInitDone", false])}) exitWith {};
params [["_actor", objNull, [objNull]], ["_operation", "", [""]], ["_id", "", [""]],["_target",objNull,[objNull,[]]]];
if (_target isEqualType [] && {!(_id=="freeField" && {_operation=="note"})}) exitWith {};
if (isNull _actor || {owner _actor != remoteExecutedOwner}) exitWith {};
[_actor, _operation, _id, remoteExecutedOwner,_target] spawn {
    isNil { _this call AFW_fnc_applyRequest };
};
