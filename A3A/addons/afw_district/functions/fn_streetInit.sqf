// Resolve the three neighbours' public work and shift anchors once per campaign.
if ((AFW_state get "streetSites") isNotEqualTo []) exitWith {};
private _center = (AFW_state get "anchors") get "momea";
private _sites = [];
{
    _x params ["_roleId", "_day", "_late"];
    private _class = (AFW_specs get _roleId) # 1;
    private _positions = [_day, _late] apply {
        private _spot = _center getPos _x;
        private _dry = _spot findEmptyPosition [0, 15, _class];
        if (_dry isEqualTo [] || {surfaceIsWater _dry}) then { _center } else { _dry }
    };
    _sites pushBack ([_roleId] + _positions);
} forEach (AFW_profile get "streetRoles");
AFW_state set ["streetSites", _sites];
