private _now=AFW_state get "fieldClock";
private _watch=((AFW_state get "campaign") get "teams") get "Harbour Watch";
if (_watch # 2=="refuge check" && {_now>=AFW_state getOrDefault ["watchUntil",0]}) then {_watch set [2,""]};
if (_now mod 15!=0) exitWith {};
private _refuge=(AFW_state get "anchors") get "refuge";
private _roster=AFW_state get "roster";
private _inbox=AFW_state get "watchInbox";
{
    private _entry=_inbox get _x;
    _entry params ["_report","_received","_handled"];
    if (_handled) then {continue};
    _entry set [2,true];
    private _source=_report # 0;
    private _age=if (count _report>=7) then {_now-(_report # 6)} else {1e6};
    private _fit=(keys AFW_specs) select {private _member=_roster getOrDefault [_x,[]];(AFW_specs get _x) # 0=="allies" && {_member isNotEqualTo []} && {_member # 0 && {_member # 3<0.46}}};
    private _reply=switch true do {
        case (_source=="PMC map note"): {"That is a possible destination. We need a sighting before changing duty."};
        case (_source=="Roadside resident" && {(_report # 3) find "Something large">=0}): {"That account is too uncertain to move the team."};
        case (_age>100): {"That sighting is old. We are keeping our present duty."};
        case (_watch # 0!="" || {_watch # 2!=""}): {"We already have a commitment. We will stay on it."};
        case (count _fit<2 || {AFW_state get "nasua"!="offered"}): {"We cannot spare a pair for the repair crew."};
        default {
            _watch set [2,"refuge check"];AFW_state set ["watchUntil",_now+90];
            {private _unit=AFW_objects getOrDefault [_x,objNull];
             if (alive _unit && {local _unit}) then {_unit doMove _refuge} else {(_roster get _x) set [1,+_refuge]};
            } forEach _fit;
            "We will check the repair crew at the refuge. Our escort is unavailable until we finish."
        };
    };
    ["watch-reply/"+_x,"Harbour Watch",_refuge,format ["Re %1, grid %2. Seen %3:%4, relayed %5:%6. %7",_source,_report # 2,(_report # 1) # 3,(_report # 1) # 4,(_entry # 3) # 3,(_entry # 3) # 4,_reply]] call AFW_fnc_fieldIntel;
} forEach (keys _inbox);
