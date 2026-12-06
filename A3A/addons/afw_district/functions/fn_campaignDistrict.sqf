params ["_profile","_index","_nasuaActors"];
    _profile params ["_id", "_name", "_places"];
    private _towns = createHashMap;
    {
        _x params ["_town", "_name", "_stance", "_concern"];
        _towns set [_town, createHashMapFromArray [
            ["stance",+_stance], ["endorsed",[]], ["status","open"], ["grace",-1],
            ["reason",_concern], ["service","local"], ["renewals",0], ["promise",false]
        ]];
    } forEach _places;
    private _ids = if (_index == 0) then {+_nasuaActors} else {[]};
    for "_i" from count _ids to 11 do { _ids pushBack format ["%1-field-%2", _id, _i + 1] };
    private _post = createHashMap;
    private _south = _index == 1;
    {
        _post set [_x, [
            "fit", 0, if (_forEachIndex >= 8) then {"post"} else {
                if (_forEachIndex < 5 && {_index == 0}) then {"yard"} else {
                    if (_south && {_forEachIndex < 2}) then {"inspection"} else {""}
                }
            }
        ]];
    } forEach _ids;
    createHashMapFromArray [
        ["towns",_towns], ["post",_post], ["status","operating"], ["political",0],
        ["negotiated",0], ["terms",false], ["reason","The occupation still holds the post."],
        ["stoodDown",false], ["replacement",0], ["successor",""], ["exitMembers",[]],
        ["inspection",_index == 1]
    ]
