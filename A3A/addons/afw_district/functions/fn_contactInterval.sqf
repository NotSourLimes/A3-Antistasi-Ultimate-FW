// Previous tick's live objects own all native contact. State contains only elapsed virtual exposure.
params ["_s"];
private _members=_s get "actors";private _dest=_s get "destination";
private _at={params ["_id"];private _r=_members get _id;_r # 5 && {(_r # 2) distance2D _dest<90}};
private _allies=(_s get "allies") select {[_x] call _at};
private _enemy=(_s get "enemy") select {[_x] call _at};
if (_allies isEqualTo [] || {_enemy isEqualTo []}) exitWith {};
private _ticket=_s getOrDefault ["ticket","LR-RELIEF-01"];
// A materialised caller needs an actual perceived opponent. A virtual call belongs
// to the local encounter model and its co-located living teams.
private _native=(_allies+_enemy) findIf {!isNull (AFW_reliefObjects getOrDefault [_x,objNull])}>=0;
if (_native && {!(_s getOrDefault ["contactStarted",false])}) then {
    _allies=_allies select {
        private _caller=AFW_reliefObjects getOrDefault [_x,objNull];
        alive _caller && {lifeState _caller!="INCAPACITATED"} && {_enemy findIf {
            private _other=AFW_reliefObjects getOrDefault [_x,objNull];
            alive _other && {_caller knowsAbout _other>=1 || {([_caller,"VIEW",_other] checkVisibility [eyePos _caller,aimPos _other])>0.45}}
        }>=0}
    };
};
if (_allies isEqualTo []) exitWith {};
if !(_s getOrDefault ["contactStarted",false]) then {
    _s set ["contactStarted",true];
    ["contact/"+_ticket,"Harbour Watch",(_members get (_allies # 0)) # 2,"We have contact at the Nasua workshop turning. We cannot see beyond the road."] call AFW_fnc_fieldIntel;
};
if (_s getOrDefault ["remoteSettled",false]) exitWith {};
if (isNil {_s get "contactRisk"}) then {
    // Stable across two loads of the same older slot. Some shifts pass without an injury.
    private _seed=format ["%1/%2/%3",_ticket,_s get "origin",_s get "enemy"];
    private _value=0;{_value=(31*_value+_x) mod 8191} forEach toArray _seed;
    _s set ["contactRisk",20+(_value mod 145)];
};
if (_native) exitWith {};
private _elapsed=(_s getOrDefault ["remoteElapsed",0])+1;_s set ["remoteElapsed",_elapsed];
private _risk=_s get "contactRisk";
if (_elapsed<_risk) exitWith {};
_s set ["remoteSettled",true];
private _affected=[];
{
    private _team=_x;
    private _id=_team # (_risk mod count _team);
    private _r=_members get _id;
    if (_r # 4<0.46) then {_r set [4,0.50];_affected pushBack _id};
} forEach ([[_allies],[_enemy],[_allies,_enemy]] # (_risk mod 3));
diag_log format ["[AFW] %1 remote contact at %2 | elapsed %3 | roster injuries %4",_ticket,date,_elapsed,_affected];
