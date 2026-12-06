if (!hasInterface) exitWith {};
private _display = findDisplay 77211;
private _index = lbCurSel (_display displayCtrl 1710);
if (_index < 0) exitWith {};
private _row = (uiNamespace getVariable ["AFW_opsRows",[]]) param [_index,[]];
if (_row isEqualTo []) exitWith {};
_row params ["","","_operation","_id"];
closeDialog 0;
if (_id == "localMap") exitWith {[(AFW_board # 1) get (["delivery","momeaArea"] select (_operation == "road"))] call AFW_fnc_locate};
if (_id == "supplierUI") exitWith {[_operation] spawn AFW_fnc_supplierView};
if (isServer && {local player}) then {
    isNil { [player,_operation,_id,clientOwner] call AFW_fnc_applyRequest };
} else {
    [player,_operation,_id] remoteExecCall ["AFW_fnc_request",2];
};
