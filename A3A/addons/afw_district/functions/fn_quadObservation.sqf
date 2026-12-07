params ["_rec","_id","_ownerSight","_otherSight","_driverId","_where","_when","_permitted","_slip","_clock"];
private _status=_rec getOrDefault ["case",""];
if !(_status in ["","closed","unreported"]) exitWith {false};
// The owner recognises an authorised collection; a bystander did not see the key agreement.
if (_permitted && {_ownerSight!=""}) exitWith {false};
if (_ownerSight=="" && {_otherSight==""}) exitWith {false};
if (_status!="unreported") then {
    private _serial=(_rec getOrDefault ["serial",0])+1;
    _rec set ["serial",_serial];_rec set ["suffix",if (_serial==1) then {_id} else {_id+"-"+str _serial}];
    _rec set ["accounts",createHashMap];_rec set ["eventSlip",if (_permitted) then {+_slip} else {[]}];_rec set ["clarified",""];
    _rec set ["time",+_when];_rec set ["at",+_where];_rec set ["age",0];_rec set ["case","unreported"];
    _rec set ["openedTick",_clock];_rec set ["subject",""];_rec set ["caller",""];
};
private _accounts=_rec get "accounts";
if (_otherSight!="" && {!("neighbour" in _accounts)}) then {
    // The neighbour can describe the departure, but has no basis to name this driver.
    _accounts set ["neighbour",["vague",+_when,+_where,""]];
};
if (_ownerSight!="" && {!("owner" in _accounts)}) then {
    private _subject=if (_ownerSight=="clear") then {_driverId} else {""};
    _accounts set ["owner",[_ownerSight,+_when,+_where,_subject]];
    _rec set ["caller","owner"];_rec set ["evidence",_ownerSight];_rec set ["subject",_subject];
    _rec set ["case","witnessed"];_rec set ["checkIn",true];
} else {
    // Lina calls about an unconfirmed departure by the clinic. Niko will speak in person.
    if (_otherSight!="" && {_id=="MOM"}) then {_rec set ["caller","neighbour"];_rec set ["evidence","vague"];_rec set ["case","witnessed"]};
};
true
