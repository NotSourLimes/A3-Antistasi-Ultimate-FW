// Sample only a registered district movement. Each device owns its visibility history.
params ["_event","_category","_position",["_object",objNull]];
if (!isServer || {isRemoteExecuted}) exitWith {};
private _sample={
    params ["_device","_kit","_wide"];
    private _cache=_device+"-lens";
    private _samples=AFW_shiftLocal getOrDefault [_cache,createHashMap,true];
    if (_kit get "state"!="deployed" || {_position isEqualTo []} || {fog>=0.65} || {sunOrMoon<0.25}) exitWith {_samples deleteAt _event};
    private _loc=_kit get "position";
    private _range=_loc distance2D _position;
    if (_range<2 || {_range>([110,265] select _wide)} || {!_wide && {cos ((_loc getDir _position)-(_kit get "heading"))<0.64}}) exitWith {_samples deleteAt _event};
    private _lens=ATLToASL (_loc vectorAdd [0,0,_kit getOrDefault ["lensHeight",[0.9,16] select _wide]]);
    private _subject=ATLToASL (_position vectorAdd [0,0,1.5]);
    if (terrainIntersectASL [_lens,_subject] || {([AFW_shiftLocal getOrDefault [_device,objNull],"VIEW",_object] checkVisibility [_lens,_subject])<0.38}) exitWith {_samples deleteAt _event};
    private _serial=_kit getOrDefault ["deployment",0];
    private _representation=if (isNull _object) then {"offscreen"} else {netId _object};
    if (!(_event in _samples) && {count _samples>=16}) then {
        private _expired=(keys _samples) select {diag_tickTime-((_samples get _x) # 3)>6};
        {_samples deleteAt _x} forEach _expired;
    };
    private _last=_samples getOrDefault [_event,[]];
    _samples set [_event,[_serial,+_position,_representation,diag_tickTime]];
    if (_last isEqualTo [] || {_last # 0!=_serial} || {_last # 2!=_representation} || {diag_tickTime-(_last # 3)>6}) exitWith {};
    private _before=_last # 1;
    private _distance=_before distance2D _position;
    if (_distance<0.8 || {_distance>45}) exitWith {};
    private _direction=["north","north-east","east","south-east","south","south-west","west","north-west"] # ((round ((_before getDir _position)/45)) mod 8);
    private _key=format ["%1-%2-%3",_device,_serial,_event];
    private _legacy="cam-"+_event;
    if (!_wide && {_serial<=1} && {_legacy in (AFW_state get "fieldReports")}) exitWith {};
    private _detail=if (_wide) then {format ["Vehicle-sized movement toward the %1. Type and occupants unclear.",_direction]} else {format ["One %1 moving %2. Occupants and destination unknown.",_category,_direction]};
    [_key,["Field camera 01","Tethered balloon 01"] select _wide,_position,_detail] call AFW_fnc_fieldIntel;
};
["camera",AFW_state get "fieldKit",false] call _sample;
["balloon",AFW_state get "balloon",true] call _sample;
