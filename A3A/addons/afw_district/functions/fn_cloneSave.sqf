// The stock save stores plugin values as compileFinal snapshots.
if (_this isEqualType createHashMap) exitWith {
    private _copy = createHashMap;
    { _copy set [_x, _y call AFW_fnc_cloneSave] } forEach _this;
    _copy
};
if (_this isEqualType []) exitWith {
    _this apply { _x call AFW_fnc_cloneSave }
};
_this
