// The collection receipt brings Miri back. Availability follows her actual shift and health.
private _case=AFW_state getOrDefault ["overdue",createHashMap];
private _receipt=_case getOrDefault ["receipt",""];
private _home=_receipt in ["people","both","vanLost"];
private _record=(_case getOrDefault ["people",createHashMap]) getOrDefault ["mechanic",[]];
private _miri=AFW_overdueObjects getOrDefault ["mechanic",objNull];
private _fit=_home && {_record param [4,false]} && {
    if (isNull _miri) then {(_record param [3,1])<0.85} else {alive _miri && {damage _miri<0.85} && {lifeState _miri!="INCAPACITATED"}}
};
private _open=_fit && {daytime>=7 && {daytime<18}} && {AFW_state get "yardOwner"!="occupation"};
private _staff=if (_open) then {"Miri is on shift. Bring workshop spares to her at the Nasua desk or to the refuge clerk."} else {
    if (_fit) then {"Nasua receiving is closed. Miri works 07:00–18:00 when the yard is safe. The refuge clerk takes spares now."}
    else {"Miri is unavailable. Take workshop spares to the receiving clerk at the mechanics' refuge."}
};
private _fuel=switch (_receipt) do {
    case "both": {["NAS 14 is home with one reserve refill.","NAS 14 is home. Its reserve refill has been issued."] select (_case getOrDefault ["issued",false])};
    case "people": {"NAS 14 is still out. Recover it through Field contracts to bring back its refill."};
    case "vanLost": {"NAS 14 was lost. Its refill is unavailable."};
    default {"The workshop refill is unavailable while NAS 14 is away."};
};
[_open,_staff+" "+_fuel]
