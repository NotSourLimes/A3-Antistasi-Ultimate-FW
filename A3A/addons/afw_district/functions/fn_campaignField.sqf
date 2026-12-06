params ["_op","_mode"];
private _districtId = _op get "district";
private _profile = AFW_campaignWorld select (AFW_campaignWorld findIf {_x # 0 == _districtId});
private _sites = _profile # 5;
private _kind = _op get "kind";
private _id = _op get "id";
private _registry = _op get "actors";
private _site = _sites get "meeting";
private _enemy = [];
if (_mode == "armed") then {
    _op set ["enemyDuty",["","inspection"] select (_kind == "recovery")];
    _enemy = [_op,"reserve",[3,2,4] select (["council","recovery","depot"] find _kind)] call AFW_fnc_campaignDuty;
};
if (_mode == "armed" && {_enemy isEqualTo []}) exitWith {
    "The post has no eligible field group for this branch. Use the local civilian route."
};
private _spawnNear = {
    params ["_name","_type","_role","_anchor","_offset","_bearing"];
    private _nominal = _anchor getPos [_offset,_bearing];
    private _pos = _nominal findEmptyPosition [0,10,_type];
    if (_pos isEqualTo [] || {surfaceIsWater _pos}) then { _pos = _nominal };
    _registry set [_name,[_type,_role,_pos,_bearing,0,true]];
};
{
    [_x,["B_T_Soldier_SL_F","B_T_Soldier_AR_F","B_T_Soldier_F","B_T_Soldier_GL_F"] # (_forEachIndex mod 4),"enemy",
        _sites get "opposition",_forEachIndex * 6,85] call _spawnNear;
} forEach _enemy;
if (_kind == "depot") then {
    [_op,_sites get "refuge"] call AFW_fnc_depotCrew;
} else { if (_kind == "council") then {
    [_id + "-delegate-1","C_Man_casual_2_F_tanoan","civil",_site,3,160] call _spawnNear;
    [_id + "-delegate-2","C_Man_casual_3_F_tanoan","civil",_site,5,200] call _spawnNear;
    if (_mode == "armed") then {
        [_id + "-guard","I_Soldier_F","ally",_site,8,25] call _spawnNear;
    };
} else {
    private _bay = _sites get "bay";
    private _reviewed = [_bay,"C_Offroad_01_F",true] call AFW_fnc_pickupBay;
    if (_reviewed isNotEqualTo [] && {(_reviewed # 0) distance2D _bay < 85}) then {
        _bay = _reviewed # 0;
        _registry set [_id + "-vehicle",["C_Offroad_01_F","vehicle",_bay,_reviewed # 1,0,true]];
    };
    _op set ["vehicleSite",_bay];
    [_id + "-driver","C_Man_casual_1_F_tanoan","civil",_bay,8,210] call _spawnNear;
    [_id + "-medic","C_Man_casual_2_F_tanoan","civil",_bay,10,235] call _spawnNear;
} };
_op set ["fieldAt",+date];
_op set ["mode",_mode];
_op set ["stage",["field","escort"] select (_kind == "depot")];
_op set ["ticks",0];
[_op,true] call AFW_fnc_campaignActors;
[_districtId,_id,"briefed",_op get "stage",format ["%1, crew destination %2",_mode,_site]] call AFW_fnc_campaignLog;
if (_kind == "depot") exitWith {"Stay with Alain and Mina as they walk from the roadside shelter to the clinic depot."};
if (_kind in ["council","depot"]) then {
    localize (["STR_AFW_R06_COUNCIL_NEXT","STR_AFW_R06_DEPOT_NEXT"] select (_kind == "depot"))
} else {
    "Mere's lead is on the map. Find the people at the lower lane, then decide whether you can also release the co-op offroad."
}
