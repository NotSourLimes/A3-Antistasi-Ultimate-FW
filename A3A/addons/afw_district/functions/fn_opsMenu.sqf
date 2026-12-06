params [["_mode","operations"]];
if (!hasInterface || {isNil "AFW_board"}) exitWith {};
if (_mode == "tablet") exitWith {
    if (!isNull (findDisplay 77211)) then { closeDialog 0 };
    if (isServer && {local player}) then {
        isNil { [player,"inbox","momea",clientOwner] call AFW_fnc_applyRequest };
    } else {
        [player,"inbox","momea"] remoteExecCall ["AFW_fnc_request",2];
    };
};
if (!isNull (findDisplay 77210)) then {closeDialog 0};
if (isNull (findDisplay 77211) && {!createDialog "AFW_Operations"}) exitWith {};
disableSerialization;
private _display = findDisplay 77211;
private _list = _display displayCtrl 1710;
private _heading = _display displayCtrl 1712;
private _description = _display displayCtrl 1711;
private _balance = (AFW_board # 1) get "balance";
private _titles = createHashMapFromArray [
    ["operations","Field contracts"],["field","Local actions"],["supplier","Supplier & gear"],
    ["liaison","Resistance liaison"],["solo","Solo test tools"],["depot","Alain Varo"],["lami","Mere Katoa"]
];
_heading ctrlSetText format ["%1  |  %2 shared credits",_titles getOrDefault [_mode,"Operations"],_balance];
private _rows = [_mode] call AFW_fnc_opsOptions;
uiNamespace setVariable ["AFW_opsRows",_rows];
_list ctrlRemoveAllEventHandlers "LBSelChanged";
lbClear _list;
{_list lbAdd (_x # 0)} forEach _rows;
private _empty = "Nothing to do here right now. Open the field tablet for your next stop.";
if (_mode == "depot") then {
    private _board = AFW_board # 1;
    _empty = _board getOrDefault ["depotReport",""];
    if (_empty == "" || {_board getOrDefault ["depotActive",false]}) then {
        _empty = "Open the field tablet for the crew's current task and destination.";
    };
};
_description ctrlSetText _empty;
_list ctrlAddEventHandler ["LBSelChanged",{
    params ["_control","_index"];
    private _row = (uiNamespace getVariable ["AFW_opsRows",[]]) param [_index,[]];
    if (_row isEqualTo []) exitWith {};
    private _text = _row # 1;
    ((ctrlParent _control) displayCtrl 1711) ctrlSetText (if (_text == "") then {_row # 0} else {_text});
}];
if (_rows isNotEqualTo []) then {_list lbSetCurSel 0};
