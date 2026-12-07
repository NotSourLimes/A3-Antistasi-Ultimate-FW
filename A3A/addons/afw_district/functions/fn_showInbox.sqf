if (!hasInterface) exitWith {};
if (isRemoteExecuted && {remoteExecutedOwner != 2}) exitWith {};
if (!isRemoteExecuted && {!isServer}) exitWith {};

params ["_status", ["_observed", []], ["_area", []], ["_summary", ""], ["_state", ""],
    ["_station", ""], ["_enquiry", ""], ["_updates", []], ["_district", []], ["_street", []], ["_campaign", []],["_history",false]];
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
    default {if ((AFW_board # 1) get "relayOrdered") then {"Station receiver: Awaiting a dispatch summary."} else {"Station reports are available through the supplier’s dispatch receiver."}};
};
private _road=(AFW_board # 1) getOrDefault ["roadDuty",[]];
if (_road isNotEqualTo []) then {
    _body="NASUA SPARES · SELA MANU<br/>"+(_road # 3)+"<br/>"+((_road # 4) joinString "<br/>")+"<br/><br/>"+_body;
};
private _collection=(AFW_board # 1) getOrDefault ["overdue",[]];
if (_collection isNotEqualTo [] && {(_collection # 2) isNotEqualTo []}) then {
    _body="<t color='#9db8ac'>NASUA COLLECTION BOOK · PREVIOUS ENTRIES</t><br/>"+((_collection # 2) joinString "<br/>")+"<br/>"+(_collection # 9)+"<br/>"+((_collection # 7) # 1)+"<br/><br/>"+_body;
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
private _board = AFW_board # 1;
{
    _x params ["_source","_when","_grid","_summary"];
    if (_source=="Harbour Watch" && {count _x>=7}) then {
        private _minutes=floor (((_board getOrDefault ["watchMinute",0])-floor ((_x # 6)/60)) max 0);
        _summary=_summary+format [" · %1",["within the last minute",format ["about %1 active minutes ago",_minutes]] select (_minutes>0)];
    };
    if (count _x>=6 && {_when isNotEqualTo (_x # 5)}) then {private _d=_x # 5;_summary=_summary+format [" (delivered %1/%2 %3)",_d # 2,_d # 1,[_d # 3+(_d # 4)/60,"HH:MM"] call BIS_fnc_timeToString]};
    _body=format ["<t color='#9db8ac'>%1 · grid %2</t><br/>%3/%4 %5 · %6<br/><br/>%7",_source,_grid,_when # 2,_when # 1,[_when # 3+(_when # 4)/60,"HH:MM"] call BIS_fnc_timeToString,_summary,_body];
} forEach (_board getOrDefault ["fieldReports",[]]);
private _balloon=_board getOrDefault ["balloon",[]];
if (_balloon isNotEqualTo [] && {_balloon # 0!="store"}) then {
    private _site=if (_balloon # 0 in ["deployed","exhausted","lost"]) then {" · anchor grid "+mapGridPosition (_balloon # 2)} else {""};
    _body=format ["BALLOON 01 · %1 · %2s charge%3<br/><br/>%4",_balloon # 0,_balloon # 3,_site,_body];
};
private _route=_board get "fieldRoute";
private _after = _board getOrDefault ["depotAfter",[]];
if (_after isNotEqualTo [] && {(_board getOrDefault ["postDestination",[]]) isNotEqualTo []}) then {
    _body = format ["<t color='#b5e1ce'>Clinic pump running</t><br/>Last update %1 · %2<br/>Next: %5<br/>Eastern post · %3<br/><br/>%4",format ["%1:%2",_after # 1 # 3,(["","0"] select (_after # 1 # 4 < 10)) + str (_after # 1 # 4)],_after # 0,_after # 2,_body,_route # 3];
};
private _freight=_board getOrDefault ["priorities",[]];
private _reports="";
if (_freight isNotEqualTo [] && {_freight # 0!=""}) then {
    _reports="<t color='#b5e1ce'>District dispatch · Nasua and Ouméré</t><br/>"+((_freight # 4) joinString "<br/>")+"<br/><br/>";
};
_body=_reports+_body;
private _display=findDisplay 77210;
(_display displayCtrl 77412) ctrlShow (call AFW_fnc_soloTools);
private _switch=_display displayCtrl 77413;
_switch ctrlSetText (["District dispatch","Assignment"] select _history);
_switch buttonSetAction (["['dispatch'] call AFW_fnc_opsMenu","['tablet'] call AFW_fnc_opsMenu"] select _history);
if (!_history) then {
    private _cue=_board getOrDefault ["workCue",[]];
    private _work="";
    private _next=_route # 3;
    if (_cue isNotEqualTo [] && {!(_cue # 7)}) then {
        _next=_cue # 1;
        if (_cue # 2>=0) then {_work=format [" · %1/%2",_cue # 2,_cue # 3]};
    };
    private _active=_board get "active"!="" || {_board get "campaignBusy"} || {(_freight param [1,""])!=""};
    private _heading=if (_active) then {"Current assignment"} else {"Field desk"};
    private _grid=if ((_route # 0) isEqualTo []) then {""} else {format [" · grid %1",mapGridPosition (_route # 0)]};
    _body=format ["<t color='#b5e1ce'>%1 · %2%3</t><br/>%4%5<br/><br/>%6",_heading,_route # 2,_grid,_next,_work,_body];
};
private _mark = (findDisplay 77210) displayCtrl 77411;
if ((_board getOrDefault ["postDestination",[]]) isNotEqualTo []) then {_mark ctrlSetText "Mark post"};
_mark ctrlEnable ((_route # 0) isNotEqualTo [] || {_after isNotEqualTo []});
private _control = (findDisplay 77210) displayCtrl 1001;
_control ctrlSetStructuredText parseText _body;
_control ctrlSetPositionH ((ctrlTextHeight _control) + 0.018 * safeZoneH);
_control ctrlCommit 0;
