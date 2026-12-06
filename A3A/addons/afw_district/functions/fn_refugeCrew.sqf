private _refuge = (AFW_state get "anchors") get "refuge";
(["repair"] call AFW_fnc_groupUnits) select { _x distance2D _refuge < 32 }
