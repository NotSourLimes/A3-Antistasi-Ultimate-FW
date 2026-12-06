params ["_district", "_id", "_from", "_to", "_cause"];
diag_log format ["[AFW R09] slot=%1 rev=%2 machine=%3 district=%4 id=%5 from=%6 to=%7 cause=%8",
    A3A_saveTarget param [1, ""], AFW_state getOrDefault ["revision",0],
    ["listen","dedicated"] select isDedicated, _district, _id, _from, _to, _cause];
