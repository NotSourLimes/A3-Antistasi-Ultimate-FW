if (!hasInterface) exitWith {};
private _display = findDisplay 77211;
private _index = lbCurSel (_display displayCtrl 1710);
if (_index < 0) exitWith {};
private _row = (uiNamespace getVariable ["AFW_opsRows",[]]) param [_index,[]];
if (_row isEqualTo []) exitWith {};
_row params ["","","_operation","_id"];
private _available=[uiNamespace getVariable ["AFW_opsMode","operations"]] call AFW_fnc_opsOptions;
if (!(_row in _available)) exitWith {
    systemChat "The dispatch book has changed. Review the current entry.";
    [uiNamespace getVariable ["AFW_opsMode","operations"]] call AFW_fnc_opsMenu;
};
closeDialog 0;
if (_id=="fieldMap") exitWith {
    openMap true;systemChat "Click the suspected destination. This is a PMC hypothesis.";
    if (!isNil "AFW_noteMap") then {removeMissionEventHandler ["MapSingleClick",AFW_noteMap]};
    AFW_noteMap=addMissionEventHandler ["MapSingleClick",{
        params ["","_pos"];removeMissionEventHandler ["MapSingleClick",_thisEventHandler];AFW_noteMap=nil;
        if (isServer) then {[player,"note","freeField",clientOwner,_pos] call AFW_fnc_applyRequest} else {[player,"note","freeField",_pos] remoteExecCall ["AFW_fnc_request",2]};
        openMap false;
    }];
    [] spawn {waitUntil {uiSleep 0.2;!visibleMap};if (!isNil "AFW_noteMap") then {removeMissionEventHandler ["MapSingleClick",AFW_noteMap];AFW_noteMap=nil}};
};
if (_id=="knownSite") exitWith {[((AFW_board # 1) get _operation)] call AFW_fnc_locate};
if (_id=="tablet") exitWith {["tablet"] call AFW_fnc_opsMenu};
if (_id == "localMap") exitWith {[(AFW_board # 1) get (["delivery","momeaArea"] select (_operation == "road"))] call AFW_fnc_locate};
if (_id == "supplierUI") exitWith {[_operation] spawn AFW_fnc_supplierView};
if (isServer && {local player}) then {
    isNil { [player,_operation,_id,clientOwner] call AFW_fnc_applyRequest };
} else {
    [player,_operation,_id] remoteExecCall ["AFW_fnc_request",2];
};
