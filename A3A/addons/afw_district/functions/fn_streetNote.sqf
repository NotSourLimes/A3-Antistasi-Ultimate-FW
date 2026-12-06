// Keep attributed statements separate. Each case/event gets one durable inbox card.
if (!isServer || {isRemoteExecuted}) exitWith {};
params ["_event", "_source", "_message"];
private _id = (AFW_profile get "serviceCaseId") + "-" + _event;
private _notes = AFW_state get "liaison";
if !(_id in _notes) then {
    private _area = (AFW_state get "streetCase") # 2;
    _notes set [_id, [_source, +date, +_area, _message]];
};
