// Publish the confirmed stop. Dispatch has no live tracker in the collection van.
private _case = AFW_state get "overdue";
private _stage = _case get "stage";
private _sites = AFW_state get "anchors";
private _desk = (_sites get "yard") getPos [15,100];
private _shelter = _sites get "refuge";
private _open = daytime >= 7 && {daytime < 18};
private _witness = [_shelter,_desk] select _open;
private _route = switch (_stage) do {
    case "clerk": {[_desk,_desk,"Nasua workshop desk","Ask Ema about Miri. If Ema is away, read the signed collection book beside her desk.",false]};
    case "witness": {
        private _place = ["Nasua mechanics' refuge","Nasua workshop desk"] select _open;
        private _resident = AFW_overdueObjects getOrDefault ["resident",objNull];
        if (alive _resident) then {_witness = getPosATL _resident};
        [_witness,_witness,_place,"Ask Niko where he saw the van, or read the collection book at Nasua workshop.",false]
    };
    case "search": {[_shelter,_shelter,"Nasua mechanics' refuge","Find Miri Varo beside the collection van marked NAS 14. Speak to her.",false]};
    case "walk";
    case "drive": {[_desk,_desk,"Nasua workshop desk",["Walk Miri to the workshop desk. The van can wait.","Drive NAS 14 to the workshop desk with Miri aboard."] select (_stage=="drive"),true]};
    case "recovery": {private _pos=_case get "lastSeen"; [_pos,_pos,"Nasua collection van","Bring NAS 14 back to the workshop desk and park beside the collection book.",true]};
    default {[]};
};
if (_stage in ["clerk","walk","drive","recovery"] && {AFW_state get "yardOwner"=="occupation"} && {
    (["occupation"] call AFW_fnc_groupUnits) findIf {alive _x && {_x distance2D _desk<150}}>=0
}) then {_route set [3,(_route # 3)+" The yard is still held by the occupation."]; _route set [4,true]};
[_stage,_route,+(_case get "reports"),_case get "receipt",_desk,_case get "station",_case get "receipt"=="both" && {!(_case getOrDefault ["issued",false])},call AFW_fnc_workshopDesk]
