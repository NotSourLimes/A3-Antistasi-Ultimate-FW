params ["_result","_reason"];
private _campaign = AFW_state get "campaign";
private _op = _campaign get "active";
if (count _op == 0) exitWith { "" };
private _kind = _op get "kind";
private _id = _op get "id";
private _districtId = _op get "district";
private _townId = _op get "town";
private _stage = _op get "stage";
private _roles = AFW_campaignWorld select ((AFW_campaignWorld findIf {_x # 0 == _districtId}) max 0);
private _sites = _roles # 5;
private _credit = 0;
private _family = "";
private _effect = [0,0,0];
private _team = _op getOrDefault ["team",""];
[_op,false] call AFW_fnc_campaignActors;

if (_kind in ["council","depot"]) then {
    _op set ["hall",["occupation","civic"] select (_result in ["signed","operating"])];
    if (_result == "postponed") then { _op set ["hall","closed"] };
    _op set ["signatures",_result == "signed"];
    _op set ["delegatesSafe",_result in ["signed","operating","evacuated","postponed"]];
    [_op,["returned","hall lost"] select (_result in ["evacuated","hall lost"])] call AFW_fnc_campaignDuty;
    switch (_result) do {
        case "operating";
        case "signed": {
            _effect = [1,1,1];
            _family = ["council signatures","depot transfer"] select (_kind == "depot");
            _credit = [100,110] select (_kind == "depot");
            if (_kind == "depot") then {
                private _town = (((_campaign get "districts") get _districtId) get "towns") get _townId;
                _town set ["service","civic depot"];
            };
        };
        case "evacuated": { _effect = [1,-1,-1]; _credit = 45 };
        case "hall lost": { _effect = [-1,-1,-1] };
    };
};
if (_kind == "recovery") then {
    [_op,"returned"] call AFW_fnc_campaignDuty;
    private _assetId = _id + "-vehicle";
    private _owned = _result == "crew and vehicle";
    private _alive = _result in ["crew and vehicle","crew only"];
    _op set ["crewSafe",_alive];
    _op set ["vehicleOwner",["occupation","civic co-op"] select _owned];
    if (_owned) then {
        private _vehicle = AFW_campaignObjects getOrDefault [_assetId,objNull];
        if (alive _vehicle) then {
            _vehicle setFuel 1;
            _vehicle lock 0;
            (_campaign get "assets") set [_assetId,[getPosATL _vehicle,getDir _vehicle,damage _vehicle,1,true]];
            [_districtId,_assetId,"impounded","civic co-op",format ["%1 plated %2",getPosATL _vehicle,getPlateNumber _vehicle]] call AFW_fnc_campaignLog;
        };
    };
    if (_alive) then {
        _family = "crew rescue";
        _effect = [1,1,0];
        _credit = 55;
    } else {
        _effect = [-1,-1,0];
    };
    if (_owned) then { _effect set [2,1]; _credit = 85 };
};
if (_kind == "civic") then {
    _family = ["service supplies","charter restoration"] select (_op get "renewal");
    _effect = [1,1,0];
    _credit = 30;
    if (_op get "agreement") then { _family = "public service agreement"; _effect = [1,0,1]; _credit = 0 };
    private _town = (((_campaign get "districts") get _districtId) get "towns") get _townId;
    _town set ["service","civic supply appointment"];
    if (_town get "status" == "suspended") then { _town set ["status","open"]; _town set ["grace",-1] };
};
private _closed = _campaign get "closed";
_closed set [_id,[_kind,_districtId,_townId,_result,_reason,+date,_op]];
_campaign set ["active",createHashMap];
[_districtId,_id,_stage,_result,_reason] call AFW_fnc_campaignLog;
if (_result != "postponed") then {
    [_districtId,_townId,_id,_family,_effect,_reason,_credit] call AFW_fnc_campaignCommit;
};
if (_team != "") then {
    private _assignment = (_campaign get "teams") get _team;
    _assignment set [2,""];
    [_districtId,_team,_id,"returned","the temporary Lami duty has ended"] call AFW_fnc_campaignLog;
};

// Give surviving combatants an exit waypoint. Actual local casualties are kept in the receipt.
private _enemy = AFW_campaignAi getOrDefault ["enemy",grpNull];
if (!isNull _enemy && {local _enemy}) then {
    for "_i" from (count waypoints _enemy - 1) to 0 step -1 do { deleteWaypoint [_enemy,_i] };
    private _destination = ["opposition","meeting"] select (_result in ["hall lost","evacuated"] && {_kind in ["council","depot"]});
    private _waypoint = _enemy addWaypoint [_sites get _destination,0];
    _waypoint setWaypointType (["MOVE","HOLD"] select (_destination == "meeting"));
    _enemy setCurrentWaypoint _waypoint;
};
AFW_campaignAi = createHashMap;
AFW_campaignOrders = createHashMap;
_reason
