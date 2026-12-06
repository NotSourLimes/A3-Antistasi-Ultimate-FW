// Validation and settlement share one unscheduled server transaction.
params ["_actor"];
if (!isServer || {isRemoteExecuted} || {AFW_state get "nasua" != "contact"} ||
    {AFW_state get "active" != "nasua"} || {"nasua" in AFW_resumePending}) exitWith { [] };
private _yard = (AFW_state get "anchors") get "yard";
private _truck = AFW_objects getOrDefault [AFW_profile get "offroadId", objNull];
private _enemy = ["occupation"] call AFW_fnc_groupUnits;
private _contested = AFW_state get "occupationOrder" == "contest" && {_enemy findIf {_x distance2D _yard < 65} >= 0};
if (!alive _actor || {_actor distance2D _yard >= 28} || {_contested} || {!alive _truck} ||
    {AFW_state get "repairTime" < 75} || {AFW_state get "holdTime" < 28}) exitWith { [] };
["nasua", "held", "The repair was complete and the field team secured the uncontested yard."] call AFW_fnc_settle
