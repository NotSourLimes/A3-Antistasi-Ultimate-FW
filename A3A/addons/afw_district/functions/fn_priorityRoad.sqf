// Walk the native road graph in bounded batches. The stored route contains positions only.
params ["_run","_position","_destination"];
if (!isServer || {isRemoteExecuted}) exitWith {_position};
private _path=_run getOrDefault ["freightPath",[]];
if (_path isEqualTo []) then {
    private _search=AFW_serviceObjects getOrDefault ["freightSearch",createHashMap];
    if (count _search==0) then {
        private _nearest={params ["_pos"]; private _roads=_pos nearRoads 300;private _best=objNull;
            {if (roadsConnectedTo _x isNotEqualTo [] && {isNull _best || {_x distance2D _pos<_best distance2D _pos}}) then {_best=_x}} forEach _roads; _best};
        private _first=[_position] call _nearest;
        private _last=[_destination] call _nearest;
        if (!isNull _first && {!isNull _last}) then {
            _search=createHashMapFromArray [["queue",[_first]],["head",0],["parents",createHashMapFromArray [[str _first,objNull]]],["end",_last]];
            AFW_serviceObjects set ["freightSearch",_search];
        };
    };
    if (count _search==0) exitWith {_run set ["freightRouteFailed",true]};
    private _queue=_search get "queue";
    private _head=_search get "head";
    private _parents=_search get "parents";
    private _end=_search get "end";
    for "_i" from 1 to 100 do {
        if (_head>=count _queue || {_head>=24000}) exitWith {_run set ["freightRouteFailed",true]};
        private _node=_queue # _head; _head=_head+1;
        if (_node==_end) exitWith {
            while {!isNull _node} do {_path pushBack (getPosATL _node);_node=_parents get (str _node)};
            reverse _path; _path pushBack (+_destination);
            _run set ["freightPath",_path];
            AFW_serviceObjects deleteAt "freightSearch";
        };
        {private _key=str _x;if !(_key in _parents) then {_parents set [_key,_node];_queue pushBack _x}} forEach roadsConnectedTo _node;
    };
    _search set ["head",_head];
};
if (_path isEqualTo []) exitWith {_position};
private _next=_path # 0;
private _distance=_position distance2D _next;
if (_distance<=12) exitWith {_path deleteAt 0; +_next};
_position getPos [12,_position getDir _next]
