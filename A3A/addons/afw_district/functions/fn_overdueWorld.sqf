// One workshop desk, three finite civilian identities and one collection van.
params ["_visitors"];
if (!isServer || {isRemoteExecuted} || {_visitors isEqualTo []}) exitWith {};
private _c=AFW_state get "overdue";
private _stage=_c get "stage";
private _desk=((AFW_state get "anchors") get "yard") getPos [15,100];
private _shelter=(AFW_state get "anchors") get "refuge";
private _open=daytime>=7 && {daytime<18};
private _shift=([_shelter,_desk] select _open) getPos [6,230];
private _people=_c get "people";
private _active=!(_stage in ["offered","delegated"]);
private _roles=[
    ["book","Land_CampingTable_small_F",_desk,"Workshop collection book"],
    ["clerk","C_Man_casual_2_F_tanoan",_desk getPos [2,90],"Ema Viri"],
    ["resident","C_Man_casual_1_F_tanoan",_shift,"Niko Tavu"]
];
if (_active) then {
    _roles append [["van","C_Van_01_transport_F",_shelter getPos [9,120],"NAS 14"],["mechanic","C_Man_UtilityWorker_01_F",_shelter getPos [5,120],"Miri Varo"]];
};
{
    _x params ["_role","_class","_site","_name"];
    private _record=_people getOrDefault [_role,[_class,_site,0,0,true,1],true];
    private _unit=AFW_overdueObjects getOrDefault [_role,objNull];
    if (_role=="resident" && {isNull _unit} && {_record # 4}) then {_record set [1,_shift]};
    if (isNull _unit && {_record # 4} && {_visitors findIf {_x distance2D (_record # 1)<220}>=0}) then {
        private _pos=_record # 1;
        private _id="NAS-COL-01/"+_role;
        private _existing=(nearestObjects [_pos,[_class],35]) select {_x getVariable ["AFW_actorId",""]==_id};
        if (_existing isNotEqualTo []) then {
            _unit=_existing # 0;
            AFW_overdueObjects set [_role,_unit]; AFW_overdueTargets pushBackUnique _unit;
            publicVariable "AFW_overdueTargets";
            continue
        };
        if (_role in ["book","van"]) then {
            _unit=createVehicle [_class,_pos,[],0,"NONE"];
            if (_role=="van") then {_unit setPlateNumber "NAS 14"; _unit setFuel (_record # 5); _unit lock ([0,2] select (_stage in ["clerk","witness","search"]))}
            else {
                _unit allowDamage false;
                private _book=createSimpleObject ["Land_File1_F",getPosASL _unit];
                _book attachTo [_unit,[0,0,0.43]];
            };
        } else {
            if (_role=="mechanic" && {_stage=="drive"}) then {
                private _car=AFW_overdueObjects getOrDefault ["van",objNull];
                if (alive _car && {_pos distance2D _car<8}) then {_pos=(getPosATL _car) getPos [5,getDir _car+90]};
            };
            private _group=createGroup [civilian,true];
            _unit=_group createUnit [_class,_pos,[],0,"NONE"];
            _unit setName _name;
            _unit disableAI "PATH";
        };
        if (!isNull _unit) then {
            _unit setDir (_record # 2); _unit setDamage (_record # 3);
            if (_role=="van") then {
                private _hits=_record param [6,[[],[]]];
                {_unit setHitPointDamage [_x,(_hits # 1) # _forEachIndex]} forEach (_hits # 0);
            };
            if (_role=="clerk") then {
                _unit addEventHandler ["FiredNear",{
                    params ["_clerk"];
                    if (isServer && {alive _clerk}) then {_clerk setVariable ["AFW_lastShotsAt",AFW_state get "fieldClock"]};
                }];
            };
            _unit addEventHandler ["Killed",{
                params ["_unit"];
                private _role=_unit getVariable "AFW_collectionRole";
                private _r=((AFW_state get "overdue") get "people") get _role;
                _r set [4,false]; _r set [3,1]; _r set [1,getPosATL _unit];
            }];
            _unit setVariable ["AFW_actorId","NAS-COL-01/"+_role,true];
            _unit setVariable ["AFW_collectionRole",_role,true];
            AFW_overdueObjects set [_role,_unit]; AFW_overdueTargets pushBack _unit; publicVariable "AFW_overdueTargets";
            diag_log format ["[AFW] NAS-COL-01 materialised | %1 | %2 | %3",_role,_name,getPosATL _unit];
        };
    };
} forEach _roles;
[_c,_desk] call AFW_fnc_deskCheck;
private _resident=AFW_overdueObjects getOrDefault ["resident",objNull];
if (alive _resident && {_resident distance2D _shift>8} && {_resident getVariable ["AFW_shift",""]!=str _open}) then {
    _resident setVariable ["AFW_shift",str _open];_resident enableAI "PATH";_resident doMove _shift;
};
if (_c get "station"=="waiting" && {AFW_state get "duty"=="station"} && {AFW_state get "active"!="momea"}) then {
    private _roster=AFW_state get "roster";
    private _ready=[AFW_profile get "investigatorId",AFW_profile get "driverId"] findIf {
        private _r=_roster getOrDefault [_x,[]];private _u=AFW_objects getOrDefault [_x,objNull];
        _r isEqualTo [] || {!(_r # 0)} || {_r # 3>=0.85} || {!isNull _u && {!alive _u || {damage _u>=0.85}}}
    };
    if (_ready<0) then {
        _c set ["station","checked"];
        (_c get "reports") pushBack "La Rochelle duty desk: the filed collection slip gives the mechanics' refuge. Nobody has signed Miri back in.";
        if (_stage in ["clerk","witness"]) then {_c set ["stage","search"]};
        diag_log "[AFW] NAS-COL-01 | station cross-check complete | duty crew remained at station";
    };
};
private _miri=AFW_overdueObjects getOrDefault ["mechanic",objNull];
private _van=AFW_overdueObjects getOrDefault ["van",objNull];
private _finish={
    params ["_receipt","_line"];
    _c set ["receipt",_receipt];_c set ["stage","closed"];
    (_c get "reports") pushBack _line;
    diag_log format ["[AFW] NAS-COL-01 settled | %1 | %2",_receipt,_line];
};
if (!_active) exitWith {};
if (_stage=="closed" && {_c get "receipt"=="people"} && {!((_people get "van") # 4) || {!isNull _van && {!alive _van}}}) exitWith {["vanLost","Workshop book: NAS 14 was lost before recovery."] call _finish};
if (_stage in ["clerk","witness","search","walk","drive"] && {!((_people get "mechanic") # 4) || {!isNull _miri && {!alive _miri}}}) exitWith {
    ["lost","Workshop book: Miri was lost. The collection duty is closed."] call _finish
};
if (_stage=="drive" && {alive _miri} && {!isNull _van && {!canMove _van}}) then {
    unassignVehicle _miri; moveOut _miri; _stage="walk";_c set ["stage","walk"];
    (_c get "reports") pushBack "Miri: The van cannot move. Come with me to the workshop on foot.";
    diag_log "[AFW] NAS-COL-01 | return interrupted | mechanic continuing on foot";
};
if (_stage in ["drive","walk"] && {alive _miri}) then {
    if (_stage=="drive" && {alive _van} && {isNull objectParent _miri} && {_miri distance _van<20}) then {_miri assignAsCargo _van; _miri moveInCargo _van};
    if (_stage=="walk" && {_visitors findIf {_x distance _miri<45}>=0} && {_miri distance2D _desk>9} && {unitReady _miri}) then {_miri enableAI "PATH"; _miri doMove _desk};
    if (_visitors findIf {_x distance2D _desk<24}>=0 && {_miri distance2D _desk<22} &&
        {_stage=="walk" || {alive _van && {objectParent _miri==_van} && {abs speed _van<3}}}) then {
        unassignVehicle _miri; moveOut _miri; _miri enableAI "PATH"; _miri doMove (_desk getPos [3,180]);
        if (_stage=="drive") then {["both","Workshop book: Miri and NAS 14 are back. Park a vehicle by the book to claim the van's one reserve refill."] call _finish}
        else {if (alive _van || {isNull _van && {((_people get "van") # 4)}}) then {
            if (alive _van) then {_c set ["lastSeen",getPosATL _van]; _van lock 0} else {_c set ["lastSeen",+((_people get "van") # 1)]}; ["people","Workshop book: Miri came home on foot. NAS 14 is still out. Its recovery is on the HQ board."] call _finish}
              else {["vanLost","Workshop book: Miri returned on foot. NAS 14 was lost."] call _finish}};
    };
};
if (_stage=="recovery" && {!isNull _van}) then {
    if (!alive _van) exitWith {["vanLost","Workshop book: NAS 14 was lost before it could return."] call _finish};
    if (canMove _van && {_van distance2D _desk<22} && {abs speed _van<3} && {_visitors findIf {_x distance2D _van<12}>=0}) then {
        ["both","Workshop book: Miri's collection van is back. One workshop refill is available beside the book."] call _finish
    };
};
