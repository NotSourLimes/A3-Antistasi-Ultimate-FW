private _campaign = AFW_state get "campaign";
private _districts = _campaign get "districts";
private _teams = _campaign get "teams";
private _covered = (keys _teams) select {
    private _duty = _teams get _x;
    _duty # 2 == "" && {_duty # 0 != ""} && {_duty # 1 != ""} && {
        private _district = _districts get (_duty # 0);
        _district get "status" == "civilian handover" &&
            {((_district get "towns") get (_duty # 1)) get "status" == "staffed"}
    }
};
private _backers = [];
{ _backers pushBackUnique ((_teams get _x) # 0) } forEach _covered;
_backers sort true;
_backers
