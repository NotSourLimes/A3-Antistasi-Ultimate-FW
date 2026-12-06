// Active actors live in the operation checkpoint. A saved casualty cannot respawn.
params ["_op", ["_build",false]];
private _registry = _op get "actors";
private _groups = AFW_campaignAi;
{
    private _key = _x;
    _y params ["_class","_role","_pos","_dir","_damage","_alive"];
    private _unit = AFW_campaignObjects getOrDefault [_key,objNull];
    if (!_build) then {
        if (!isNull _unit) then {
            _y set [2,getPosATL _unit];
            _y set [3,getDir _unit];
            _y set [4,damage _unit];
            _y set [5,alive _unit];
        };
        continue
    };
    if (!_alive || {_key in AFW_campaignObjects}) then { continue };
    private _unit = objNull;
    if (_role == "vehicle") then {
        _unit = createVehicle [_class,_pos,[],0,"CAN_COLLIDE"];
        _unit setDir _dir;
        _unit setVectorUp (surfaceNormal getPosATL _unit);
        _unit lock 2;
        _unit setFuel 0;
        _unit setPlateNumber "AFW LAMI";
    } else {
        private _existing = _groups getOrDefault [_role,grpNull];
        if (isNull _existing) then {
            private _side = switch (_role) do {
                case "enemy": {Occupants};
                case "ally": {teamPlayer};
                default {civilian};
            };
            _existing = createGroup [_side,true];
            _groups set [_role,_existing];
            if (_role == "civil") then { _existing setBehaviourStrong "CARELESS" } else {
                _existing setBehaviourStrong "AWARE";
                _existing setCombatMode "YELLOW";
            };
        };
        _unit = _existing createUnit [_class,_pos,[],0,"CAN_COLLIDE"];
        _unit setDir _dir;
        if (_role == "civil") then { doStop _unit };
    };
    if (!isNull _unit) then {
        _unit setVariable ["AFW_campaignActor",_key,true];
        if ((_op getOrDefault ["kind",""]) == "depot" && {_role == "civil"}) then {
            private _foreman = _key == ((_op get "id") + "-delegate-1");
            _unit setName (["Mina Ratu","Alain Varo"] select _foreman);
            if (_foreman) then { _unit setVariable ["AFW_conversation","depot",true] };
        };
        _unit setDamage _damage;
        AFW_campaignObjects set [_key,_unit];
    };
} forEach _registry;
