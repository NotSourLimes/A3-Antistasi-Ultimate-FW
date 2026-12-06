// The registrar calls the delegates and records the vote. The field team can be elsewhere.
params ["_command",["_clock",false]];
if (_command != "check") exitWith {""};
private _c = AFW_state get "campaign";
private _a = _c get "assembly";
private _state = _a get "status";
if (_state == "mandate") exitWith {""};
private _eligible = call AFW_fnc_assemblyBackers;
private _backers = _a get "backers";
private _supported = _backers isNotEqualTo [] && {(_backers - _eligible) isEqualTo []};
private _next = _state;
private _note = "";
if (_state == "called") then {
    if (!_supported) then {
        _next = "postponed";
        _note = "A district lost its staffed charter. The delegates have adjourned until the desks can send representatives again.";
    } else {
        if (_clock) then {
            private _wait = (_a getOrDefault ["remaining",36]) - 1;
            _a set ["remaining",_wait];
            if (_wait <= 0) then {
                private _terms = localize "STR_AFW_R06_ASSEMBLY_LOCAL_TERMS";
                private _other = (AFW_campaignWorld apply {_x # 0}) - _backers;
                _a set ["terms",_terms];
                _a set ["deferredDistrict",_other param [0,""]];
                { ((_c get "districts") get _x) set ["islandTerms",_terms] } forEach _other;
                _a set ["receipt",["island-mandate",+date,+_backers,_other,_terms]];
                _next = "mandate";
                _note = "The delegates ratified the mandate. The third district keeps its own terms. The signed register is at the hall.";
                ["island-mandate",150,"Coalition field account settlement after the assembly"] call AFW_fnc_postCredits;
            };
        };
    };
} else {
    if (_clock && {count _eligible >= 2}) then {
        _next = "called";
        _a set ["backers",_eligible select [0,2]];
        _a set ["remaining",36];
        _note = "The two councils sent delegates. The registrar is convening the vote at Ouméré assembly hall.";
    };
};
if (_next != _state) then {
    _a set ["status",_next];
    _a set ["note",_note];
    _a set ["reported",+date];
    _a set ["bulletin",(_a getOrDefault ["bulletin",0]) + 1];
    ["island","island-mandate",_state,_next,["Ouméré assembly registrar",_eligible,_a get "backers",_note]] call AFW_fnc_campaignLog;
};
_note
