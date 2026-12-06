params ["_send"];
private _highlights = [];
private _previousMap = [];
private _lastPostNews = "";
private _previousPlayer = objNull;
private _task = taskNull;
private _previousRoute = [];
while {true} do {
    private _board = AFW_board # 1;
    private _view = _board get "campaign";
    private _news = _board getOrDefault ["postNews",""];
    if (_news != "" && {_news != _lastPostNews}) then {systemChat _news; _lastPostNews = _news};
    private _route = _board get "fieldRoute";
    if (_route isNotEqualTo _previousRoute || {player != _previousPlayer}) then {
        if (!isNull _task && {player != _previousPlayer}) then {
            _previousPlayer removeSimpleTask _task;
            _task = taskNull;
        };
        if ((_route # 0) isEqualTo []) then {
            if (!isNull _task) then { player removeSimpleTask _task; _task = taskNull };
        } else {
            if (isNull _task) then { _task = player createSimpleTask ["AFW_field_operation"]; player setCurrentTask _task };
            _task setSimpleTaskDescription [_route # 3,_route # 2,_route # 2];
            _task setSimpleTaskDestination (_route # 0);
        };
        _previousRoute = _route;
    };
    private _areas = _view # 2;
    if (!isNull player) then {
        {
            if (_x getVariable ["AFW_postClerk",""] != "" && {!(_x getVariable ["AFW_clerkAction",false])}) then {
                _x setVariable ["AFW_clerkAction",true];
                _x addAction [format ["Ask %1: Who holds the post?",_x getVariable ["AFW_clerkName","the council clerk"]],{params ["_clerk"]; systemChat format ["%1: I have the post keys. There is no district guard on this gate. The occupation patrol from this post has ended. Police still take calls.",_clerk getVariable "AFW_postClerk"]},nil,3,true,true,"","alive _target",7];
            };
            private _mode = _x getVariable ["AFW_conversation",""];
            if (_mode != "" && {!(_x getVariable ["AFW_localConversation",false])}) then {
                _x setVariable ["AFW_localConversation",true];
                private _name = ["Speak to Mere Katoa","Speak to Alain Varo"] select (_mode == "depot");
                _x addAction [_name,{[_this # 3] call AFW_fnc_opsMenu},_mode,3,true,true,"",
                    "alive _target && {alive _this} && {isNull objectParent _this}",8];
            };
        } forEach (nearestObjects [player,["Man"],27]);
    };
    _previousPlayer = player;
    if (_areas isNotEqualTo _previousMap) then {
        { deleteMarkerLocal _x } forEach _highlights;
        _highlights = [];
        {
            _x params ["_key","_pos","_label"];
            private _marker = createMarkerLocal ["AFW_R05_" + _key,_pos];
            _marker setMarkerTypeLocal "mil_dot";
            _marker setMarkerColorLocal (["ColorCIV","ColorYellow"] select (_key in ["depot-road-shelter","depot-shelter"]));
            _marker setMarkerTextLocal _label;
            _highlights pushBack _marker;
        } forEach _areas;
        _previousMap = _areas;
    };
    sleep 0.8;
};
