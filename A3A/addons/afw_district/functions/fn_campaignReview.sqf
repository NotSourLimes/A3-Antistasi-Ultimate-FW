params ["_operation","_reason"];
private _campaign = AFW_state get "campaign";
private _review = (_campaign get "review") + 1;
_campaign set ["review",_review];
private _teams = _campaign get "teams";
private _districts = _campaign get "districts";
private _replaceDistrict = "";
private _lowestFit = 13;
{
    _x params ["_districtId","_districtName","_places"];
    private _district = _districts get _districtId;
    private _towns = _district get "towns";
    private _staffed = 0;
    {
        _x params ["_townId","_name"];
        private _town = _towns get _townId;
        private _old = _town get "status";
        private _team = (keys _teams) findIf {
            private _duty = _teams get _x;
            _duty # 0 == _districtId && {_duty # 1 == _townId} && {_duty # 2 == ""}
        };
        private _qualified = ({_x >= 1} count (_town get "stance")) >= 2 && {count (_town get "endorsed") >= 2};
        private _next = _old;
        if (_old in ["staffed","disputed"]) then {
            if (_qualified && {_team >= 0}) then {
                _next = "staffed";
                _town set ["grace",-1];
                _staffed = _staffed + 1;
            } else {
                private _until = _town get "grace";
                if (_until == -1) then {
                    _next = "disputed";
                    _town set ["grace",_review + 1];
                    if (_team < 0) then { _town set ["reason","The charter is disputed because the promised desk is uncovered."] };
                } else {
                    if (_review >= _until) then {
                        _next = "suspended";
                        _town set ["service","occupation appointment"];
                        _town set ["reason","The desk missed its grace review. Restore the town's service promise to reopen talks."];
                        {
                            if (_y # 0 == _districtId && {_y # 1 == _townId}) then { _teams set [_x,["","",_y # 2]] };
                        } forEach _teams;
                    };
                };
            };
        } else {
            if (_old in ["open","invited"]) then {
                _next = ["open","invited"] select _qualified;
            };
        };
        if (_next != _old) then {
            _town set ["status",_next];
            [_districtId,_townId,_old,_next,_town get "reason"] call AFW_fnc_campaignLog;
        };
    } forEach _places;

    private _post = _district get "post";
    // Fit people count even on field duties. Recoveries and replacements apply after both samples.
    private _fit = { (_post get _x) # 0 == "fit" } count (keys _post);
    if (_district get "status" == "operating") then {
        private _political = if (_staffed >= 2) then {(_district get "political") + 1} else {0};
        private _negotiated = if (_staffed >= 1 && {_fit <= 6}) then {(_district get "negotiated") + 1} else {0};
        _district set ["political",_political];
        _district set ["negotiated",_negotiated];
        private _withdrawal = if (_political >= 2) then {"political consolidation"} else {
            if (_negotiated >= 2 && {_district get "terms"}) then {"negotiated exit"} else {""}
        };
        private _loss = ({_x # 0 == "lost"} count (values _post)) + (_district getOrDefault ["replacedLosses",0]);
        if (_districtId == "north" && {_loss >= 4} && {AFW_state get "nasuaReceipt" isNotEqualTo []} && {((AFW_state get "serviceRun") getOrDefault ["phase",""]) in ["disabled","abandoned"]}) then {_withdrawal = "military consolidation"};
        private _finding = format ["The occupation is staying for now. %1 civic desks are staffed. Checks passed: %2 of 2 for a civic handover, %3 of 2 for a negotiated exit. %4",
            _staffed,_political,_negotiated,
            ["Council terms still needed for a negotiated exit.","The council has accepted exit terms."] select (_district get "terms")];
        if (_withdrawal != "") then {
            private _represented = _places select {(_towns get (_x # 0)) get "status" == "staffed"};
            private _successor = if (_represented isEqualTo []) then {"district caretaker"} else {(_represented # 0 # 1) + " civic council"};
            _district set ["successor",_successor];
            _district set ["status","withdrawing"];
            _finding = format ["%1 agreed. %2 has accepted responsibility. The post is waiting for its people to assemble.",_withdrawal,_district get "successor"];
            [_districtId,_operation,"operating","withdrawing",_finding] call AFW_fnc_campaignLog;
        } else {
            if (_fit < _lowestFit && {(keys _post) findIf {(_post get _x) # 0 in ["lost","stood down"]} >= 0}) then {
                _lowestFit = _fit;
                _replaceDistrict = _districtId;
            };
        };
        _district set ["reason",_finding];
        [_districtId,_operation,"review","sampled",format ["review %1 | staffed %2 | fit %3 | political %4 | negotiated %5 | %6",
            _review,_staffed,_fit,_political,_negotiated,_reason]] call AFW_fnc_campaignLog;
    };
} forEach AFW_campaignWorld;

{
    if (_y get "status" != "operating") then { continue };
    private _districtId = _x;
    {
        if (_y # 0 == "recovering") then {
            _y set [1, (_y # 1) - 1];
            if (_y # 1 < 0) then {
                _y set [0,"fit"];
                [_districtId,_x,"recovering","fit","eligible for the next review"] call AFW_fnc_campaignLog;
            };
        };
    } forEach (_y get "post");
} forEach _districts;
if (_review mod 3 == 0 && {_replaceDistrict != ""} && {_campaign get "reserve" > 0}) then {
    private _district = _districts get _replaceDistrict;
    private _post = _district get "post";
    private _vacancies = (keys _post) select { (_post get _x) # 0 in ["lost","stood down"] };
    _vacancies sort true;
    private _allocation = (count _vacancies min 2) min (_campaign get "reserve");
    for "_i" from 0 to (_allocation - 1) do {
        if ((_post get (_vacancies # _i)) # 0 == "lost") then {_district set ["replacedLosses",(_district getOrDefault ["replacedLosses",0])+1]};
        _post deleteAt (_vacancies # _i);
        private _serial = (_district get "replacement") + 1;
        _district set ["replacement",_serial];
        _post set [format ["%1-reserve-%2",_replaceDistrict,_serial],["fit",0,""]];
    };
    _campaign set ["reserve",(_campaign get "reserve") - _allocation];
    [_replaceDistrict,_operation,"regional reserve","post",format ["%1 replacements, %2 regionally available",
        _allocation,_campaign get "reserve"]] call AFW_fnc_campaignLog;
};
private _reports = _campaign get "reports";
_reports pushBack [_review,_operation,+date,_reason];
if (count _reports > 6) then { _reports deleteAt 0 };
