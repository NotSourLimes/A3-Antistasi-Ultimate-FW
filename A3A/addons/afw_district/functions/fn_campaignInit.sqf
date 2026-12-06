AFW_campaignWorld = AFW_profile get "campaignDistricts";
AFW_campaignObjects = createHashMap;
AFW_departureUnits = createHashMap;
AFW_departureGroups = createHashMap;
AFW_departureAircraft = createHashMap;
AFW_campaignOrders = createHashMap;
AFW_campaignAi = createHashMap;
private _campaign = AFW_state getOrDefault ["campaign", createHashMap];
if !(_campaign isEqualType createHashMap) exitWith { false };
if (count _campaign > 0) exitWith {
    if (_campaign getOrDefault ["version",0] != 1 ||
        {["districts","active","closed","applied","teams","assets"] findIf {isNil {_campaign get _x} || {!((_campaign get _x) isEqualType createHashMap)}} >= 0} ||
        {((AFW_campaignWorld select [0,2]) apply {_x # 0}) findIf {!(_x in (_campaign get "districts"))} >= 0}) exitWith { false };
    {
        if !((_x # 0) in (_campaign get "districts")) then {
            (_campaign get "districts") set [_x # 0, [_x,_forEachIndex,[]] call AFW_fnc_campaignDistrict];
            [_x # 0,"portfolio","legacy","opened","new district added; existing results retained"] call AFW_fnc_campaignLog;
        };
    } forEach AFW_campaignWorld;
    _campaign getOrDefault ["assembly",createHashMapFromArray [["status","idle"],["backers",[]],["terms",""],["receipt",[]]],true];
    private _active = _campaign get "active";
    if (_active getOrDefault ["kind",""] == "depot" && {!(_active getOrDefault ["depotVersion",0] == 1)}) then {
        _active set ["depotVersion",1];
        _active set ["rally",+((AFW_campaignWorld # 2 # 5) get "refuge")];
        _active set ["ticks",0];
        [_active get "district",_active get "id","R06",_active get "stage","existing crew and commitments retained for depot duty"] call AFW_fnc_campaignLog;
    };
    private _teams = _campaign get "teams";
    [_active getOrDefault ["district","region"],"checkpoint","stored","reconciled",
        format ["review %1 | operation %2 | stage %3 | Harbour Watch %4 | Lantern Liaison %5",
            _campaign get "review",_active getOrDefault ["id","none"],_active getOrDefault ["stage","idle"],
            _teams get "Harbour Watch",_teams get "Lantern Liaison"]] call AFW_fnc_campaignLog;
    true
};

private _districts = createHashMap;
private _nasuaActors = (keys AFW_specs) select {(AFW_specs get _x) # 0 == "occupation"};
_nasuaActors sort true;
{ _districts set [_x # 0,[_x,_forEachIndex,_nasuaActors] call AFW_fnc_campaignDistrict] } forEach AFW_campaignWorld;
_campaign = createHashMapFromArray [
    ["version",1], ["districts",_districts], ["active",createHashMap], ["closed",createHashMap],
    ["review",0], ["reserve",6], ["applied",createHashMap], ["reports",[]],
    ["teams",createHashMapFromArray [["Harbour Watch",["","",""]],["Lantern Liaison",["","",""]]]],
    ["assets",createHashMap], ["practice",false], ["sequence",0],
    ["assembly",createHashMapFromArray [["status","idle"],["backers",[]],["terms",""],["receipt",[]]]]
];
if (AFW_state get "active" == "nasua") then {
    ((_campaign get "teams") get "Harbour Watch") set [2,AFW_state get "yardId"];
};
AFW_state set ["campaign",_campaign];
call AFW_fnc_campaignLegacy;
true
