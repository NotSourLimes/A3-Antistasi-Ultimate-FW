// applyRequest authenticates the visitor. The tick can make only the timed default decision.
params ["_action",["_actor",objNull],["_solo",false],["_receiver",objNull]];
if (!isServer || {isRemoteExecuted} || {count AFW_prioritySites != 4}) exitWith {""};
private _p=AFW_state get "priorities";
if (count _p == 0) exitWith {"The motor pool has not opened its dispatch book yet."};
private _hq=!isNull _actor && {isNull objectParent _actor} && {_actor distance mapX <= 7};
private _choice=_p get "choice";
private _busy=AFW_state get "active" != "" || {count ((AFW_state get "campaign") get "active")>0};
if (((AFW_state getOrDefault ["overdue",createHashMap]) getOrDefault ["stage","offered"]) in ["clerk","witness","search","walk","drive","recovery"]) then {_busy=true};
if (_busy && {_action in ["clinic","yard","reliefYard","reliefClinic"]}) exitWith {"Finish your current field job before taking another load."};
if (_action == "stage") exitWith {
    if (!_solo || {!_hq} || {_choice!=""}) exitWith {"Staging is unavailable here."};
    _p set ["wait",0];
    "Open Field contracts and choose which district to cover. Staging reserves nothing."
};
if (_action in ["yard","clinic","pass","auto","roadBook"]) exitWith {
    if (_choice != "" || {_action != "auto" && {!_hq}}) exitWith {"Check the dispatch book for the current assignment."};
    if (_action == "auto" && {!isNull _actor || {_p get "wait" < 300}}) exitWith {""};
    private _campaign=AFW_state get "campaign";
    if (_action=="roadBook" && {(_busy || {((AFW_state getOrDefault ["roadDuty",createHashMap]) getOrDefault ["control",""])!="held"})}) exitWith {"The road booking is unavailable."};
    private _assigned=switch (_action) do {
        case "yard": {"clinic"};
        case "clinic";
        case "roadBook": {"yard"};
        default {if ((((_campaign get "closed") getOrDefault ["east-depot",[]]) param [3,""]) == "operating") then {"clinic"} else {"yard"}};
    };
    private _armed=false;
    
    if (_action=="yard" && {AFW_state get "nasua"=="offered"} && {((_campaign get "districts") get "north") get "status"=="operating"}) then {
        _armed=["nasua"] call AFW_fnc_acceptJob;
    };
    if (_action=="yard" && {AFW_state get "nasua"=="offered"} && {((_campaign get "districts") get "north") get "status"=="operating"} && {!_armed}) exitWith {"Harbour Watch is committed. Choose the clinic run or leave the decision to Sela."};
    _p set ["choice",_action];
    _p set ["destination",_assigned];
    _p set ["motor","queued"];
    _p set ["field",if (_action in ["yard","clinic"]) then {_action} else {""}];
    _p set ["leg",if (_armed) then {"defence"} else {"collect"}];
    private _message=if (_assigned=="yard") then {"Workshop spares take the van. The eastern clinic still needs its reserve fuel."} else {"Clinic fuel takes the van. Nasua still needs its service offroad released."};
    _p set ["dispatchNote",format ["%1 · Sela Manu: %2 Lantern Liaison can leave when its current duty ends.",[daytime,"HH:MM"] call BIS_fnc_timeToString,_message]];
    diag_log format ["[AFW] District dispatch | choice %1 | Lantern to %2 | PMC %3 | field phase %4",_action,_assigned,_p get "field",_p get "leg"];
    _p get "dispatchNote"
};
if (_action in ["reliefYard","reliefClinic"]) exitWith {
    private _district=["yard","clinic"] select (_action=="reliefClinic");
    if (!_hq || {_choice==""} || {_p get "field" != ""} || {(_p get _district) in ["received","used"]} ||
        {_district==_p get "destination" && {_p get "motor" in ["queued","travelling"]}}) exitWith {"That load is already covered."};
    _p set ["field",_district]; _p set ["leg","collect"];
    diag_log format ["[AFW] District reserve recovery | destination %1",_district];
    "Reserve collection assigned. Follow the known pickup on your field tablet."
};
if (_action=="observe") exitWith {
    if (isNull _actor || {_actor distance2D (AFW_prioritySites get "clinic")>12}) exitWith {"Read the receiving book at the Ouméré roadside clinic."};
    private _stock=switch (_p get "clinic") do {case "received":{"One reserve drum is at the bay."};case "used":{"The reserve drum has been issued."};default {"The reserve space is empty. The load has not arrived."}};
    private _line=format ["%1 · PMC inspection, Ouméré clinic: %2",[daytime,"HH:MM"] call BIS_fnc_timeToString,_stock];
    _p set ["inspection",_line]; diag_log format ["[AFW] District observation | %1",_line]; _line
};
if (_action=="refill") exitWith {
    private _vehicle=vehicle _actor;
    if (_p get "clinic"!="received" || {isNull _actor} || {driver _vehicle!=_actor} || {!(_vehicle isKindOf "LandVehicle")} ||
        {!alive _vehicle} || {_vehicle distance2D (AFW_prioritySites get "clinic")>16} || {fuel _vehicle>=0.98}) exitWith {"Bring a running land vehicle that needs fuel to the clinic bay."};
    _p set ["clinic","used"];
    if (local _vehicle) then {_vehicle setFuel 1} else {[_vehicle] remoteExecCall ["AFW_fnc_clinicRefill",owner _vehicle]};
    _p set ["clinicNote","Clinic attendant: The reserve fuel was issued to a vehicle at the roadside bay."];
    diag_log format ["[AFW] District reserve issued | clinic | vehicle %1",typeOf _vehicle];
    _p get "clinicNote"
};
private _field=_p get "field";
if (_field=="" || {isNull _actor} || {!alive _actor} || {!isNull objectParent _actor}) exitWith {""};
private _leg=_p get "leg";
private _uid=getPlayerUID _actor;
if (_uid=="") then {_uid=netId _actor};
private _source=AFW_prioritySites get (["parts","fuel"] select (_field=="clinic"));
private _drop=AFW_prioritySites get _field;
if (_action=="collect" && {_leg=="collect"}) exitWith {
    private _pos=_p getOrDefault ["packagePos",_source];
    if (_actor distance2D _pos>8) exitWith {"Move up to the marked reserve load."};
    _p set ["holder",_uid]; _p set ["packagePos",getPosATL _actor]; _p set ["leg","carry"];
    diag_log format ["[AFW] District load collected | %1 | ATL %2",_field,_p get "packagePos"];
    "Load collected. Take it to the marked receiving bay."
};
private _atWorkshop=_action=="workshopDeliver";
if (_atWorkshop) then {
    private _miri=AFW_overdueObjects getOrDefault ["mechanic",objNull];
    private _desk=((AFW_state get "anchors") get "yard") getPos [15,100];
    if (_field=="yard" && {alive _miri} && {_receiver==_miri} && {_miri distance2D _desk<=25} &&
        {_actor distance _miri<=8} && {(call AFW_fnc_workshopDesk) # 0}) then {_action="deliver";_drop=getPosATL _miri};
};
if (_action=="deliver" && {_leg=="carry"} && {_uid==_p get "holder"}) exitWith {
    if (_actor distance2D _drop>8) exitWith {"Take the load to the marked receiving bay and dismount."};
    _p set [_field,"received"]; _p set ["field",""]; _p set ["leg","done"];
    _p deleteAt "holder"; _p deleteAt "packagePos";
    _p set ["fieldNote",format ["%1 · PMC, %2: %3 handed over at the marked bay.",[daytime,"HH:MM"] call BIS_fnc_timeToString,
        if (_atWorkshop) then {"Miri Varo, Nasua workshop"} else {["Nasua refuge","Ouméré roadside clinic"] select (_field=="clinic")},["Workshop spares","Reserve fuel"] select (_field=="clinic")]];
    diag_log format ["[AFW] District handover | %1 received | ATL %2",_field,getPosATL _actor];
    _p get "fieldNote"
};
"Check the dispatch book for the active load."
