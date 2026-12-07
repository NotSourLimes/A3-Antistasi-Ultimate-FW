// Sample at the occupied desk. Only Ema's contact status and her dated words go to the team.
params ["_case","_desk"];
private _clock=AFW_state get "fieldClock";
private _old=_case getOrDefault ["deskCall",[]];
private _ema=AFW_overdueObjects getOrDefault ["clerk",objNull];
if (!alive _ema || {lifeState _ema=="INCAPACITATED"} || {_ema distance2D _desk>12} || {daytime<7 || {daytime>=18}}) exitWith {};
private _seen=(_desk nearEntities ["CAManBase",150]) select {
    alive _x && {lifeState _x!="INCAPACITATED"} && {(teamPlayer getFriend side group _x)<0.6} &&
    {side group _x!=civilian} && {primaryWeapon _x!=""} &&
    {(_ema knowsAbout _x)>1 || {sunOrMoon>0.25 && {[_ema,"VIEW",_x] checkVisibility [eyePos _ema,eyePos _x]>0.45}}}
};
private _state=switch true do {
    case (_clock-(_ema getVariable ["AFW_lastShotsAt",-1000])<15 || {_seen findIf {behaviour _x=="COMBAT"}>=0}): {"contact"};
    case (_seen isNotEqualTo []): {"soldiers"};
    default {"available"};
};
// After a warning, require a continuous quiet interval before inviting anyone back.
if (_state!="available") then {_case set ["lastAlarm",_clock]};
if (_state=="available" && {_clock-(_case getOrDefault ["lastAlarm",-1000])<45}) exitWith {};
private _line=switch (_state) do {
    case "contact":{"Ema: I've stopped taking visitors. There's fighting near the workshop. Turn back. The collection stays open."};
    case "soldiers":{"Ema: I can see armed soldiers near the workshop. Don't come to the desk now. The station keeps the signed collection slips. You can also check the dated road reports."};
    default {if (_old param [0,""] in ["soldiers","contact"]) then {"Ema: I can see the turning from my desk again. The soldiers I saw have gone. I can speak here until 18:00."} else {"Ema: I am at the workshop desk until 18:00. Come by if the approach looks clear to you."}};
};
if ((_old param [0,""])!=_state || {_clock-(_old param [1,-1000])>=60}) then {
    _case set ["deskCall",[_state,_clock,+date,_line]];
    if (_state=="available" && {_old param [0,""] in ["soldiers","contact"]}) then {
        private _card=format ["ema-reopened/%1",_case get "lastAlarm"];
        [_card,"Ema Viri",getPosATL _ema,_line] call AFW_fnc_fieldIntel;
        _case set ["lastDeskReport",_card];
    };
    if ((_old param [0,""])!=_state) then {diag_log format ["[AFW] Workshop check-in | %1 | %2 | seen %3",_state,date,_seen apply {[_x getVariable ["AFW_campaignActor",_x getVariable ["AFW_actorId",""]],typeOf _x]}]};
};
