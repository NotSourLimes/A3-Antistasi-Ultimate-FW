params ["_stage", "_campaign", "_snapshot"];
private _vehicle = (_snapshot get "roster") getOrDefault [AFW_profile get "transportId", []];
diag_log format ["[AFW] Campaign checkpoint %1 | slot %2 | world %3 | schema %4 | save %5 | revision %6 | funds %7 | cases %8/%9 | duty %10 | supplier %11 at %12 | evening %13/%14 | strategic review %15.",
    _stage, _campaign, _snapshot get "terrain", _snapshot get "schema", _snapshot getOrDefault ["saveSerial", 0], _snapshot get "revision",
    _snapshot get "balance", _snapshot get "momea", _snapshot get "nasua",
    _snapshot getOrDefault ["dutyCase", _snapshot get "caseId"], AFW_profile get "transportId", _vehicle param [1, []],
    AFW_profile get "serviceCaseId", (_snapshot get "streetCase") # 0, (_snapshot getOrDefault ["campaign",createHashMap]) getOrDefault ["review",0]];
