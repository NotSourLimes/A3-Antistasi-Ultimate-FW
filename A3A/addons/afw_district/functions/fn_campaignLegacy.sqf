// Import only completed legacy receipts and the recorded evening opening.
private _north = (AFW_campaignWorld # 0) # 0;
private _momea = ((AFW_campaignWorld # 0) # 2 # 0) # 0;
private _nasua = ((AFW_campaignWorld # 0) # 2 # 1) # 0;
private _case = AFW_state get "caseId";
private _yard = AFW_state get "yardId";
private _service = AFW_profile get "serviceCaseId";
private _campaign = AFW_state get "campaign";
private _already = _campaign get "applied";
private _quiet = AFW_state get "momeaReceipt";
if (_quiet isNotEqualTo [] && {!(_case in _already)}) then {
    [_north,_momea,_case,"enquiry", [[-1,0,0],[1,1,0]] select (_quiet # 1 == "cleared"),_quiet # 3] call AFW_fnc_campaignCommit;
};
private _result = AFW_state get "nasuaReceipt";
if (_result isNotEqualTo [] && {!(_yard in _already)}) then {
    private _district = (_campaign get "districts") get _north;
    {
        if (_y # 0 == "fit" && {_y # 2 == "yard"}) then {
            private _unit = (AFW_state get "roster") get _x;
            private _object = AFW_objects getOrDefault [_x,objNull];
            private _survived = if (isNull _object) then {_unit # 0} else {alive _object};
            private _damage = if (isNull _object) then {_unit # 3} else {damage _object};
            if (!_survived) then { _y set [0,"lost"] };
            if (_survived && {_damage >= 0.46}) then { _y set [0,"recovering"]; _y set [1,2] };
            _y set [2,["yard occupation",""] select (_result # 1 == "held")];
        };
    } forEach (_district get "post");
    [_north,_nasua,_yard,"repair",
        [[-1,-1,0],[1,1,0],[1,0,-1]] select ((["withdrawn","held","rescued"] find (_result # 1)) max 0),_result # 3] call AFW_fnc_campaignCommit;
    private _watch = ((_campaign get "teams") get "Harbour Watch");
    if (_watch # 2 == _yard) then { _watch set [2,""] };
};
private _status = (AFW_state get "streetCase") # 0;
if (_status in ["opened","deferred"] && {!(_service in _already)}) then {
    [_north,_momea,_service,"evening service", [[0,-1,-1],[0,1,1]] select (_status == "opened"),
        ["The evening counter stayed closed.","Toma and Lina opened the evening counter after the duty crew attended."] select (_status == "opened")] call AFW_fnc_campaignCommit;
};
