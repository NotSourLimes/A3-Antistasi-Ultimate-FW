params ["_kind","_district","_town",["_variant",false],["_agreement",false]];
private _campaign = AFW_state get "campaign";
private _profile = AFW_campaignWorld select (AFW_campaignWorld findIf {_x # 0 == _district});
private _sites = _profile # 5;
private _place = (_profile # 2) select ((_profile # 2) findIf {_x # 0 == _town});
private _id = _district + "-" + _kind;
if (_kind == "civic") then { _id = _id + "-" + _town + (["","-renewed","-agreement"] select (parseNumber _variant + 2 * parseNumber _agreement)) };
private _op = createHashMapFromArray [
    ["id",_id],["district",_district],["town",_town],["kind",_kind],["stage","briefed"],["fieldAt",+date],
    ["ticks",0],["absence",0],["actors",createHashMap],["enemy",[]],["team",""],["mode",""],
    ["position",+(_sites get "meeting")],["rally",+(_sites get "rally")],["renewal",_variant],
    ["agreement",_agreement],["accounts",[]],["lead",false],["teamReady",false],["vehicleProof",false],["releasePapers",false]
];
if (_kind == "depot") then {
    _op set ["depotVersion",1];
    _op set ["rally",+(_sites get "refuge")];
};
if (_kind == "civic") then {
    _op set ["position",+(_place # 4)];
    _op set ["rally",+(_place # 4)];
};
if (_kind == "recovery") then {
    private _received = +date;
    _op set ["accounts",[
        ["Lami co-op dispatcher",_received,localize "STR_AFW_R06_LAMI_DISPATCH"],
        ["Mere Katoa, mechanic",+date,localize "STR_AFW_R06_LAMI_MECHANIC"]
    ]];
};
_campaign set ["active",_op];
[_district,_id,"offered","briefed",_kind] call AFW_fnc_campaignLog;
_op
