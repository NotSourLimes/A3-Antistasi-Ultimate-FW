// Reuse Ultimate's top strip and its existing show/hide and menu registration.
if (!hasInterface || {isNil "AFW_board"}) exitWith {};
disableSerialization;
private _display = uiNamespace getVariable ["H8erHUD", displayNull];
if (isNull _display) exitWith {};
private _control = _display displayCtrl 1001;
if (isNull _control) exitWith {};

private _view = AFW_board # 1;
private _cue = _view getOrDefault ["workCue",[]];
private _field = _display displayCtrl 77410;
if (isNull _field) then {
    _field = _display ctrlCreate ["RscStructuredText",77410];
    // Keep the field instruction beside the stock hint column and below the credit strip.
    _field ctrlSetPosition [safeZoneX + 0.516*safeZoneW,safeZoneY + 0.088*safeZoneH,0.247*safeZoneW,0.116*safeZoneH];
    _field ctrlSetBackgroundColor [0.035,0.075,0.064,0.82]; _field ctrlCommit 0;
};
private _atBoard = !isNil "mapX" && {player distance2D mapX < 50};
private _show = _cue isNotEqualTo [] && {(_view get "depotActive") || {player distance2D (_cue # 6) < 210} ||
    {_cue # 7 && {_atBoard || {player distance2D (_view get "postDestination") < 90}}}};
_field ctrlShow _show;
if (_show) then {
    private _work = if (_cue # 2 < 0) then {""} else {format ["   %1 / %2",_cue # 2,_cue # 3]};
    _field ctrlSetStructuredText parseText format ["<t size='1.05' color='#b5e1ce'>%1%2</t><br/><t size='0.94'>%3</t>",_cue # 0,_work,_cue # 1];
};
private _job = _view get "active";
private _duty = switch (_job) do {
    case "momea": {format ["%1 enquiry", _view get "enquiryName"]};
    case "nasua": {format ["%1 defence", _view get "workshopName"]};
    default { (_view get "campaign") # 3 };
};
if (_duty=="") then {
    _duty=switch ((_view getOrDefault ["priorities",[]]) param [1,""]) do {
        case "clinic":{"Ouméré fuel delivery"}; case "yard":{"Nasua workshop assignment"}; default {"No active contract"};
    };
};
private _unread = (_view getOrDefault ["deskCount", 0]) > (uiNamespace getVariable ["AFW_deskRead", 0]);
private _txn = _view getOrDefault ["lastTxn", []];
private _previous = uiNamespace getVariable ["AFW_hudTxn", _txn param [0, ""]];
if (_txn isNotEqualTo [] && {_txn # 0 != _previous}) then {
    uiNamespace setVariable ["AFW_hudDeltaUntil", diag_tickTime + 7];
};
uiNamespace setVariable ["AFW_hudTxn", _txn param [0, ""]];
private _delta = "";
if (_txn isNotEqualTo [] && {diag_tickTime < (uiNamespace getVariable ["AFW_hudDeltaUntil", 0])}) then {
    _delta = format [" | %1%2", ["", "+"] select (_txn # 1 > 0), _txn # 1];
};
private _context = switch (_job) do {
    case "momea": {
        switch (_view get "momea") do {
            case "observe": {localize "STR_AFW_R06_MOMEA_PLACE"};
            case "enquiry": {if (_view get "duty" == "attending") then {"Show the officer the work order"} else {"Check the tablet for the duty crew"}};
            default {""};
        };
    };
    case "nasua": {
        switch (_view get "nasua") do {
            case "muster": {"Approach the yard to start the defence"};
            case "contact": {[_view] call AFW_fnc_repairText};
            case "evacuating": {format ["Escort the crew | %1 at refuge | %2 s", _view get "crewAtRefuge", _view get "evacRemaining"]};
            default {""};
        };
    };
    default {""};
};
private _headline = format ["Shared PMC credits %1%2 | %3%4", _view get "balance", _delta, _duty, ["", " | Desk unread"] select _unread];
private _line = if (_context == "") then {""} else {"<br/>" + _context};
private _content = _headline + _line;
if (_content isEqualTo (uiNamespace getVariable ["AFW_hudContent", ""]) &&
    {_control isEqualTo (uiNamespace getVariable ["AFW_hudControl", controlNull])}) exitWith {};
uiNamespace setVariable ["AFW_hudControl", _control];
uiNamespace setVariable ["AFW_hudContent", _content];
_control ctrlSetPosition [safeZoneX + 0.20 * safeZoneW, safeZoneY + 0.008 * safeZoneH, 0.60 * safeZoneW,
    ([0.031, 0.064] select (_line != "")) * safeZoneH];
_control ctrlSetBackgroundColor [0.035, 0.075, 0.064, 0.85];
_control ctrlSetStructuredText parseText ("<t align='center' size='0.56' color='#F1F3EC'>" + _content + "</t>");
_control ctrlCommit 0;
