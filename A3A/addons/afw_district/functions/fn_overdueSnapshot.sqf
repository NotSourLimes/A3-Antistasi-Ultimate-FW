// Object handles stay on this server. Only physical records reach the save plugin.
private _people = (AFW_state get "overdue") get "people";
{
    private _record = _people get _x;
    if (!isNull _y) then {
        _record set [1,getPosATL _y];
        _record set [2,getDir _y];
        _record set [3,damage _y];
        _record set [4,alive _y];
        if (_x == "van") then {
            _record set [5,fuel _y];
            private _hits=getAllHitPointsDamage _y;
            if (count _hits==3) then {_record set [6,[_hits # 0,_hits # 2]]};
        };
    };
} forEach AFW_overdueObjects;
