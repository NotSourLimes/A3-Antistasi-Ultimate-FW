// Older slots mixed station correspondence and team cards in one saved map.
params ["_state"];
// The older service-truck log was already shared; preserve the team's legitimate history.
private _run=_state getOrDefault ["serviceRun",createHashMap];
if (!("stationArchive" in _state) && {_run getOrDefault ["witness",""]!=""}) then {_run set ["witnessShared",true]};
private _notes=_state get "fieldReports";private _loans=_state get "loanBook";
private _private=_state getOrDefault ["stationArchive",createHashMap,true];
private _watch=_state get "watchInbox";
{
    private _card=_notes get _x;
    if (_x find "loan-"==0 || {_x find "watch-reply/loan-"==0}) then {
        _private set [_x,_card];_notes deleteAt _x;_watch deleteAt _x;
    };
    if (_x find "resident/"==0 && {!(_x in _watch)}) then {
        private _parts=_x splitString "/";
        private _r=_loans getOrDefault [_parts param [1,""],createHashMap];
        // A retained legacy card contains a grid, never invent a more precise observation.
        if (count _r>0 && {(_card param [6,-1])>=((_r getOrDefault ["roadMemory",[]]) param [6,-1])}) then {
            _r set ["roadMemory",[_x,_card # 1,_card # 2,_card # 3,_card # 0,[],_card param [6,-1]]];
        };
        _private set [_x,_card];_notes deleteAt _x;
    };
} forEach (keys _notes);
{
    private _r=_loans get _x;private _status=_r getOrDefault ["case",""];
    _r getOrDefault ["checkIn",!(_status in ["","closed"]),true];
    _r getOrDefault ["accounts",createHashMap,true];
    if (_status in ["witnessed","queued","assigned","desk"] && {count (_r get "accounts")==0}) then {
        (_r get "accounts") set ["owner",[_r getOrDefault ["evidence","vague"],_r getOrDefault ["time",date],_r getOrDefault ["at",[]],_r getOrDefault ["subject",""]]];
        _r set ["caller","owner"];
    };
} forEach (keys _loans);
