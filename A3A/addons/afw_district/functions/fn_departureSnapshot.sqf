// The campaign checkpoint stores values only. Runtime handles are rebuilt from these identities.
if (!isServer || {isNil "AFW_departureUnits"}) exitWith {};
private _districts = (AFW_state get "campaign") get "districts";
{
    private _d = _y;
    private _duty = _d getOrDefault ["departure",createHashMap];
    private _people = _duty getOrDefault ["people",createHashMap];
    {
        private _unit = AFW_departureUnits getOrDefault [_x,objNull];
        if (!isNull _unit) then {
            _y set [1,getPosATL _unit];
            _y set [2,damage _unit];
            if (!alive _unit) then {
                _y set [0,"lost"];
                ((_d get "post") get _x) set [0,"lost"];
            };
        };
    } forEach _people;
    private _craft = AFW_departureAircraft getOrDefault [_x,objNull];
    if (!isNull _craft) then {
        _duty set ["airPos",getPosATL _craft];
        _duty set ["airDamage",damage _craft];
        _duty set ["airMobile",alive _craft && {canMove _craft}];
        _duty set ["airDir",getDir _craft];
    };
} forEach _districts;
