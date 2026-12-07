// These groups are server-owned and never go through Ultimate's HC scheduler or stock AI initializers.
if (!isServer || {isRemoteExecuted}) exitWith {};

private _nasua = AFW_state get "nasua";
private _roster = AFW_state get "roster";
private _existing = allUnits + vehicles;
private _restoredOfficers = [];
{
    private _spec = AFW_specs getOrDefault [_x getVariable ["AFW_actorId", ""], []];
    if (_spec isNotEqualTo [] && {_x isKindOf "Man"}) then {
        if (_spec # 0 != "police" || {_x getVariable "AFW_actorId" == (AFW_profile get "driverId")}) then {
            AFW_groups set [_spec # 0, group _x];
        };
    };
} forEach _existing;

{
    private _id = _x;
    _y params ["_role", "_class", "_anchor", "_radius", "_bearing", "_name"];
    if (_role == "occupation" && {private _northPost = (((AFW_state get "campaign") get "districts") get "north") get "post"; private _entry = _northPost getOrDefault [_id,[]]; (_entry param [0,""]) in ["lost","departed","stood down"] || {(_entry param [2,""]) in ["departure","muster","embarked","overseas"]}}) then {continue};
    if !(_id in _roster) then { continue };
    private _job = [_id, _y] call AFW_fnc_fieldContractActor;
    if (_nasua == "offered" && {_job == "nasua"}) then { continue };
    if (_id in AFW_objects) then { continue };
    (_roster get _id) params ["_alive", "_pos", "_dir", "_damage", "_fuel", "_seat", "_loadout"];
    if (!_alive) then { continue };

    // Seated crew are saved at the vehicle's coordinates. Restoring an infantry body
    // inside its car before assigning the saved seat can inflict lethal contact damage.
    private _restoreSeat = _role == "police" && {_seat != ""};
    if (_restoreSeat) then {
        private _side = [90,270] select (_seat == "driver");
        private _staging = _pos getPos [12,_dir + _side];
        private _open = _staging findEmptyPosition [0,12,_class];
        _pos = if (_open isEqualTo []) then {_staging} else {_open};
    };
    private _replacement = _id == (AFW_profile get "transportId");
    private _index = _existing findIf {_x getVariable ["AFW_actorId", ""] == _id};
    private _actor = objNull;
    private _pending = _replacement && {!(AFW_state get "transportDelivered")};
    if (_pending && {_index == -1}) then {
        private _attempt = AFW_issuedOrders getOrDefault ["supplierBayAttempt", 0];
        private _clear = [_pos, _dir] call AFW_fnc_bayGeometry;
        private _bay = [_pos, _dir];
        if (_attempt > 0 || {!(_clear # 0)} || {nearestObjects [_pos, ["LandVehicle"], 6] isNotEqualTo []}) then {
            private _origin = if (isNil "mapX") then {[]} else {getPosATL mapX};
            _bay = [_origin, _class, true, _attempt] call AFW_fnc_pickupBay;
        };
        _pos = _bay param [0, []];
        _dir = _bay param [1, 0];
    };
    if (_replacement && {AFW_state get "transportDelivered"} && {_index == -1} && {_pos # 2 < 0.45}) then {
        private _parking = _pos findEmptyPosition [0, 10, _class];
        if (_parking isNotEqualTo [] && {!surfaceIsWater _parking}) then { _pos = _parking };
    };
    if (_pos isEqualTo [] || {_replacement && {surfaceIsWater _pos}}) then { continue };
    if (_index >= 0) then {
        _actor = _existing # _index;
    } else {
        if (_role == "vehicle") then {
            private _placement = if (_replacement && {!_pending}) then {"NONE"} else {"CAN_COLLIDE"};
            _actor = createVehicle [_class, _pos, [], 0, _placement];
            if (_id == AFW_profile get "carId") then {_actor setPlateNumber _id};
        } else {
            private _group = AFW_groups getOrDefault [_role, grpNull];
            if (isNull _group) then {
                private _side = switch (_role) do {
                    case "occupation": {Occupants};
                    case "allies": {teamPlayer};
                    default {civilian};
                };
                _group = createGroup [_side, true];
                AFW_groups set [_role, _group];
                if (_role == "police") then {
                    _group setBehaviourStrong "CARELESS";
                    _group setCombatMode "BLUE";
                };
            };
            _actor = _group createUnit [_class, _pos, [], 0, "CAN_COLLIDE"];
        };
        if (isNull _actor) then {
            diag_log format ["[AFW] Could not materialize %1 (%2).", _id, _class];
            continue
        };
        _actor setVariable ["AFW_actorId", _id, true];
        if (_replacement || {_restoreSeat}) then { _actor allowDamage false };
        _actor setDir _dir;
        if (!_replacement || {AFW_state get "transportDelivered" && {_pos # 2 >= 0.45}}) then { _actor setPosATL _pos };
        _actor setDamage _damage;
        _actor enableDynamicSimulation false;
        if (_job in AFW_resumePending) then { _actor enableSimulationGlobal false };

        if (_role == "vehicle") then {
            clearWeaponCargoGlobal _actor;
            clearMagazineCargoGlobal _actor;
            clearItemCargoGlobal _actor;
            clearBackpackCargoGlobal _actor;
            if (_id == (AFW_profile get "carId")) then { _actor lock 2 };
            if (_replacement) then {
                _actor lock ([2, 0] select (AFW_state get "transportDelivered"));
                _actor setPlateNumber "AFW HQ02";
                [_actor,AFW_state getOrDefault ["supplierCargo",[[],[],[],[]]]] call HALs_store_fnc_addContainerCargo;
                if (!_pending) then {
                    private _hits=AFW_state getOrDefault ["supplierHits",[[],[]]];
                    // Restore local damage before enabling the brief parking protection.
                    // Skip pristine hit points: several selections alias the same physical wheel.
                    _actor allowDamage true;
                    _actor setDamage _damage;
                    private _nativeHits=(getAllHitPointsDamage _actor) param [0,[]];
                    {
                        private _amount=(_hits # 1) # _forEachIndex;
                        if (_amount>0 && {_nativeHits param [_forEachIndex,""]==_x}) then {
                            _actor setHitIndex [_forEachIndex,_amount,false];
                        };
                    } forEach (_hits # 0);
                    _actor allowDamage false;
                };
                if (!_pending) then {
                    _actor setVectorUp (surfaceNormal (getPosATL _actor));
                    // Settled parking restores keep their recorded location.
                    [_actor] spawn {
                    params ["_vehicle"];
                    sleep 3;
                    if (!alive _vehicle) exitWith {};
                    if (local _vehicle) then { _vehicle allowDamage true } else {
                        [_vehicle, true] remoteExecCall ["allowDamage", _vehicle];
                    };
                    };
                };
            };
            if (_id == (AFW_profile get "offroadId")) then {
                private _available = AFW_state get "truck" == "available";
                _actor lock ([2, 0] select _available);
                if (!_available) then { _fuel = 0 };
            };
            _actor setFuel _fuel;
        } else {
            _actor setName _name;
            if (_loadout isNotEqualTo []) then { _actor setUnitLoadout ([_loadout,AFW_fieldIssue] call AFW_fnc_restoreIssue) };
            if (_role == "police" && {uniform _actor != AFW_fieldIssue # 2}) then {
                private _dress = getUnitLoadout _actor; (_dress # 3) set [0,AFW_fieldIssue # 2]; _actor setUnitLoadout _dress;
            };
            if (_role == "street") then {
                _actor enableDynamicSimulation true;
                _actor allowFleeing 0;
                _actor setCaptive true;
            };
            if (_role == "liaison") then {
                _actor setCaptive true;
                doStop _actor;
            };
            if (_role == "resident") then {
                _actor setDir (_actor getDir AFW_workPoint);
                doStop _actor;
            };
            if (_role == "police") then {
                _restoredOfficers pushBack _id;
                {
                    _actor addEventHandler [_x, {
                        params ["_unit", "_seat", "_vehicle"];
                        if (_vehicle getVariable ["AFW_actorId", ""] == (AFW_profile get "carId")) then {
                            [toLower _thisEvent, format ["%1 | %2 | phase %3", _unit getVariable "AFW_actorId", _seat, AFW_state get "duty"]] call AFW_fnc_logDuty;
                        };
                    }];
                } forEach ["GetInMan", "GetOutMan"];
                _actor setCaptive true;
                _actor disableAI "AUTOCOMBAT";
                _actor addEventHandler ["FiredNear", {
                    params ["_officer", "_shooter", "_distance"];
                    if (AFW_state get "momea" != "enquiry" || {_distance > 35} || {isNull _shooter}) exitWith {};
                    if !(side group _shooter in [teamPlayer, Occupants, Invaders]) exitWith {};
                    if ([vehicle _officer, "VIEW"] checkVisibility [eyePos _officer, eyePos _shooter] > 0.25) then {
                        AFW_state set ["danger", "An officer directly witnessed nearby gunfire."];
                    };
                }];
            };
            if (_role in ["resident", "police"]) then {
                _actor addEventHandler ["Hit", {
                    params ["_unit", "_source", "_damage", "_instigator"];
                    if (_unit getVariable ["AFW_actorId",""] in [AFW_profile get "driverId",AFW_profile get "investigatorId"] && {AFW_state get "dutyCase" == "MOM-ROAD-01"} && {!isNull _instigator}) then {
                        AFW_roadAttacker = _instigator;
                    };
                    if (AFW_state get "momea" in ["observe", "enquiry"] && {!isNull _instigator} && {_instigator != _unit}) then {
                        AFW_state set ["danger", "The resident or duty crew was injured by hostile fire."];
                    };
                }];
            };
        };
    };
    AFW_objects set [_id, _actor];
    if (_pending) then { [_actor, _pos, _dir] call AFW_fnc_placeSupply };
} forEach AFW_specs;

// When a projection is created, restore the saved car occupants.
private _car = AFW_objects getOrDefault [AFW_profile get "carId", objNull];
if (alive _car && {local _car}) then {
    {
        private _officer = AFW_objects getOrDefault [_x, objNull];
        if (!alive _officer || {!local _officer} || {!isNull objectParent _officer}) then { continue };
        private _savedSeat = (_roster get _x) # 5;
        if (_savedSeat == "") then { continue };
        switch (["cargo", "driver"] select (_x == (AFW_profile get "driverId"))) do {
            case "driver": {
                if (isNull driver _car) then {
                    _officer assignAsDriver _car;
                    _officer moveInDriver _car;
                };
            };
            case "cargo": {
                _officer assignAsCargo _car;
                _officer moveInCargo _car;
            };
        };
    } forEach _restoredOfficers;
};

// Restore ordinary damage immediately after the seating pass, including a missing or disabled car.
{private _officer = AFW_objects getOrDefault [_x,objNull]; if (!isNull _officer && {local _officer}) then {_officer allowDamage true}} forEach _restoredOfficers;
