// Snapshot the objects before serialisation or removing a distant scene.
private _run = AFW_state getOrDefault ["serviceRun",createHashMap];
private _car=AFW_serviceObjects getOrDefault ["clinicCar",objNull];
if (!isNull _car) then {_run set ["clinicPos",getPosATL _car]; _run set ["clinicDamage",damage _car]};
private _truck = AFW_serviceObjects getOrDefault ["vehicle",objNull];
if (isNull _truck || {count _run == 0}) exitWith {};
_run set ["position",getPosATL _truck];
_run set ["vehicleDamage",damage _truck];
private _damage=getAllHitPointsDamage _truck;
if (count _damage == 3) then {_run set ["hitPoints",[_damage # 0,_damage # 2]]};
_run set ["direction",getDir _truck];
_run set ["fuel",fuel _truck];
{
    private _unit = AFW_serviceObjects getOrDefault [_x,objNull];
    if (!isNull _unit) then {
        _y set [0,alive _unit]; _y set [1,damage _unit]; _y set [2,getPosATL _unit];
        _y set [3,objectParent _unit == _truck];
    };
} forEach (_run get "crew");
