if (!isServer || {isRemoteExecuted}) exitWith {};

// The district tick supplies the current eligible field team.
params ["_players"];
private _anchors = AFW_state get "anchors";

private _phase = AFW_state get "nasua";
private _yard = _anchors get "yard";
private _refuge = _anchors get "refuge";
private _truck = AFW_objects getOrDefault [(AFW_profile get "offroadId"), objNull];

if (_phase == "muster" && {_players findIf {_x distance2D _yard < 105} >= 0}) then {
    _phase = "contact";
    AFW_state set ["nasua", _phase];
    diag_log format ["[AFW] %1 committed to %2. %3 is defending.", AFW_state get "occupationId", AFW_state get "yardId", AFW_state get "alliedId"];
};
if (_phase in ["contact", "evacuating"] && {!("nasua" in AFW_resumePending)}) then {
    private _elapsed = AFW_state get "fightTime";
    if (_phase == "contact") then {
        _elapsed = _elapsed + 1;
        AFW_state set ["fightTime", _elapsed];
    };
    private _crew = ["repair"] call AFW_fnc_groupUnits;
    private _present = _players findIf {_x distance2D _yard < 240} >= 0;
    private _absence = if (_present) then {0} else {(AFW_state get "absence") + 1};
    AFW_state set ["absence", _absence];
    private _occupiers = ["occupation"] call AFW_fnc_groupUnits;
    if (_phase == "contact" && {_elapsed >= 45} && {count _occupiers <= 1} &&
        {AFW_state get "occupationOrder" == "contest"} && {_players findIf {_x distance2D _yard < 65} >= 0}) then {
        AFW_state set ["occupationOrder", "break-off"];
        diag_log format ["[AFW] %1 broke off after its field strength fell to %2.", AFW_state get "occupationId", count _occupiers];
    };
    private _threat = AFW_state get "occupationOrder" == "contest" && {_occupiers findIf {_x distance2D _yard < 65} >= 0};

    if (_phase == "contact") then {
        [_threat] call AFW_fnc_repair;
        private _secured = _players findIf {_x distance2D _yard < 28} >= 0 && {!_threat} && {_elapsed >= 90};
        private _previousHold = AFW_state get "holdTime";
        private _hold = if (_secured) then {(_previousHold + 1) min 28} else {0};
        AFW_state set ["holdTime", _hold];
        if ((_previousHold == 28) != (_hold == 28)) then {
            diag_log format ["[AFW] Yard security %1 | %2 -> %3/28 | repair %4/75 | %5.",
                AFW_state get "yardId", _previousHold, _hold, AFW_state get "repairTime", AFW_state get "repairState"];
        };
        private _defended = _players findIf {_x distance2D _yard < 65} >= 0 || {
            (["allies"] call AFW_fnc_groupUnits) findIf {_x distance2D _yard < 65} >= 0
        };
        private _pressure = if (_threat && {!_defended}) then {(AFW_state get "pressure") + 1} else {0};
        AFW_state set ["pressure", _pressure];
        if (_pressure >= 35) then {
            ["nasua", "withdrawn", "The occupation held the yard unopposed before the crew escaped."] call AFW_fnc_settle;
        };
    } else {
        private _evac = (AFW_state get "evacTime") + 1;
        AFW_state set ["evacTime", _evac];
        private _safe = call AFW_fnc_refugeCrew;
        if (_safe isNotEqualTo [] && {count _safe == count _crew || {_evac >= 110} || {_absence >= 24}}) then {
            ["nasua", "rescued", "At least one mechanic reached the refuge after the coalition conceded the yard."] call AFW_fnc_settle;
        };
        if (_crew isEqualTo [] || {_evac >= 150}) then {
            diag_log format ["[AFW] Nasua evacuation ended. Mobile mechanics and metres to refuge %1.",
                _crew apply {[_x getVariable "AFW_actorId", round (_x distance2D _refuge)]}];
            private _why = [
                "The evacuation window expired while the mechanics were still short of the refuge.",
                "No mechanic was able to continue the evacuation."
            ] select (_crew isEqualTo []);
            ["nasua", "withdrawn", _why] call AFW_fnc_settle;
        };
    };
    if (_absence >= 24) then {
        ["nasua", "withdrawn", "The field team was down or absent before it secured the yard or extracted a mechanic."] call AFW_fnc_settle;
    };
    if (_phase == "contact" && {_elapsed >= 480}) then {
        ["nasua", "withdrawn", "The field team's defence window expired before it secured a result."] call AFW_fnc_settle;
    };
};
if (_phase != "offered" && {!("nasua" in AFW_resumePending)} && {!alive _truck}) then {
    AFW_state set ["truck", "lost"];
};
