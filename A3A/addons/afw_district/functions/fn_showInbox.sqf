if (!hasInterface) exitWith {};
if (isRemoteExecuted && {remoteExecutedOwner != 2}) exitWith {};
if (!isRemoteExecuted && {!isServer}) exitWith {};

params ["_status", ["_observed", []], ["_area", []], ["_summary", ""], ["_state", ""],
    ["_station", ""], ["_enquiry", ""], ["_updates", []], ["_district", []], ["_street", []], ["_campaign", []]];
if (!createDialog "AFW_FieldInbox") exitWith {};
uiNamespace setVariable ["AFW_deskRead", (AFW_board # 1) getOrDefault ["deskCount", 0]];

private _body = switch (_status) do {
    case "received": {
        private _pad = { format ["%1%2", ["", "0"] select (_this < 10), _this] };
        private _clock = { format ["%1:%2", (_this # 3) call _pad, (_this # 4) call _pad] };
        private _cards = [format [
            "<t color='#9db8ac'>%1 DISPATCH</t><br/>Observed %2 | %3, grid %4<br/>%5<br/><t color='#c7d9c0'>%6</t>",
            toUpper _station, _observed call _clock, _enquiry, mapGridPosition _area, _summary, _state
        ]];
        {
            _x params ["_source", "_time", "_grid", "_message"];
            _cards pushBack format ["<t color='#9db8ac'>%1</t><br/>%2 | %3, grid %4<br/>%5",
                _source, _time call _clock, _enquiry, mapGridPosition _grid, _message];
        } forEach _updates;
        _cards joinString "<br/><br/>"
    };
    case "waiting": {"The station is relaying its dispatch summary."};
    default {"Receiver authorised. No dispatch summary received."};
};
if (_district isNotEqualTo []) then {
    _district params ["_site", "_position", "_date", "_notice"];
    private _pad = { format ["%1%2", ["", "0"] select (_this < 10), _this] };
    private _clock = format ["%1:%2", (_date # 3) call _pad, (_date # 4) call _pad];
    _body = format ["<t color='#9db8ac'>LANTERN LIAISON</t><br/>%1 | %2 desk, grid %3<br/>%4<br/><br/>%5",
        _clock, _site, mapGridPosition _position, _notice, _body];
};
if (_street isNotEqualTo []) then {
    private _latest = _street # 0;
    _latest params ["_source", "_time", "_grid", "_statement"];
    private _account = _street param [1, []];
    private _pad = {format ["%1%2", ["", "0"] select (_this < 10), _this]};
    private _stamp = format ["%1:%2", (_time # 3) call _pad, (_time # 4) call _pad];
    private _secondary = if (_account isEqualTo []) then {""} else {
        format ["<br/>%1 — %2", _account # 0, _account # 3]
    };
    _body = format ["<t color='#9db8ac'>EVENING SERVICE</t><br/>%1 | %2 | grid %3<br/>%4%5<br/><br/>%6",
        _source, _stamp, mapGridPosition _grid, _statement, _secondary, _body];
};
if (_campaign isNotEqualTo []) then {
    _body = "<t color='#9db8ac'>DISTRICT OPERATIONS</t><br/>" + (_campaign joinString "<br/>") + "<br/><br/>" + _body;
};
private _route = (AFW_board # 1) get "fieldRoute";
private _approach = if ((_route # 1) isEqualTo []) then {""} else {
    format [localize "STR_AFW_R06_TABLET_APPROACH",mapGridPosition (_route # 1)]
};
_body = format ["<t color='#c7d9c0'>%1</t><br/>%2<br/>%3<br/>%4<br/><br/>%5",
    format [localize "STR_AFW_R06_TABLET_CURRENT",_route # 2],_route # 3,_approach,
    localize "STR_AFW_R06_TABLET_TRAVEL_NOTE",_body];
private _control = (findDisplay 77210) displayCtrl 1001;
_control ctrlSetStructuredText parseText _body;
_control ctrlSetPositionH ((ctrlTextHeight _control) + 0.018 * safeZoneH);
_control ctrlCommit 0;
