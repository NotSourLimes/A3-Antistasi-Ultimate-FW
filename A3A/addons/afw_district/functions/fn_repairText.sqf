params ["_view"];
private _key = switch (_view get "repairState") do {
    case "working": {"YARD_WORK"};
    case "complete": {"YARD_COMPLETE"};
    case "mechanic outside yard": {"YARD_PAUSE_AWAY"};
    case "crew incapacitated": {"YARD_PAUSE_DOWN"};
    case "crew lost": {"YARD_PAUSE_LOST"};
    case "truck lost": {"YARD_PAUSE_TRUCK"};
    case "restore": {"YARD_PAUSE_RESTORE"};
    default {"YARD_PAUSE_START"};
};
private _yard = localize (["STR_AFW_R06_YARD_CONTEST","STR_AFW_R06_YARD_OWN"] select (_view get "secure"));
format ["%1. %2",_yard,localize ("STR_AFW_R06_" + _key)]
