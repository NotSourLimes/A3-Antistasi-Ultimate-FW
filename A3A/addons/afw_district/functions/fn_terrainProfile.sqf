// Profiles bind persistent roles to terrain identifiers. Tanoa keeps its original save IDs.
params ["_world"];
if (_world != "Tanoa") exitWith { createHashMap };

private _actors = createHashMapFromArray [
    ["MOM-RES-01", ["resident", "C_Man_casual_1_F_tanoan", "momea", 0, 0, "Mika Nali"]],
    ["LR-DUTY-01-A", ["police", "B_GEN_Soldier_F", "station", 3, 90, "Officer Teva"]],
    ["LR-DUTY-01-B", ["police", "B_GEN_Soldier_F", "station", 4, 270, "Officer Rua"]],
    ["LR-CAR-01", ["vehicle", "B_GEN_Offroad_01_gen_F", "station", 0, 0, "Duty car"]],
    ["NAS-OCC-01-A", ["occupation", "B_T_Soldier_SL_F", "staging", 0, 0, "Field leader"]],
    ["NAS-OCC-01-B", ["occupation", "B_T_Soldier_AR_F", "staging", 8, 90, "Automatic rifleman"]],
    ["NAS-OCC-01-C", ["occupation", "B_T_Soldier_F", "staging", 8, 270, "Rifleman"]],
    ["NAS-OCC-01-D", ["occupation", "B_T_Soldier_GL_F", "staging", 12, 180, "Grenadier"]],
    ["NAS-OCC-01-E", ["occupation", "B_T_Soldier_F", "staging", 12, 45, "Rifleman"]],
    ["NAS-ALL-01-A", ["allies", "I_Soldier_TL_F", "yard", 14, 90, "Coalition lead"]],
    ["NAS-ALL-01-B", ["allies", "I_Soldier_F", "yard", 16, 270, "Coalition rifleman"]],
    ["NAS-REP-01", ["repair", "C_Man_casual_2_F_tanoan", "yard", 6, 45, "Ana Tane"]],
    ["NAS-REP-02", ["repair", "C_Man_casual_3_F_tanoan", "yard", 6, 225, "Jo Varo"]],
    ["NAS-TRUCK-01", ["vehicle", "C_Offroad_01_F", "yard", 0, 0, "Service offroad"]]
];
private _transportId = "HQ-OFFROAD-02";
private _clinicId = "MOM-CARE-01";
private _shopId = "MOM-SHOP-01";
_actors set [_clinicId, ["street", "C_Man_casual_2_F_tanoan", "", 0, 0, "Lina Varo"]];
_actors set [_shopId, ["street", "C_Man_casual_3_F_tanoan", "", 0, 0, "Toma Ratu"]];
private _liaisonIds = ["AFW-LIAISON-01", "AFW-LIAISON-02"];
_actors set [_liaisonIds # 0, ["liaison", "C_Man_casual_1_F_tanoan", "", 0, 0, "Sela Manu"]];
_actors set [_liaisonIds # 1, ["liaison", "C_Man_casual_3_F_tanoan", "", 0, 0, "Koa Ratu"]];
_actors set [_transportId, ["vehicle", "C_Offroad_01_F", "", 0, 0, "Supplier offroad"]];
createHashMapFromArray [
    ["world", "Tanoa"], ["towns", ["La Rochelle", "Momea", "Nasua", "Lami", "Lifou", "Tanouka", "Ouméré", "Port-Boisé", "Lijnhaven"]],
    ["priorityStops",createHashMapFromArray [["parts",["","yard"]],["yard",["","refuge"]],["fuel",["east","bay"]],["clinic",["east","refuge"]]]],
    ["roadDutyStop","yard"],
    ["motorStops",[["yard","parts"],["clinic","clinic"]]],
    ["campaignDistricts",call AFW_fnc_campaignProfile],
    ["enquiryName", "Momea"], ["stationName", "La Rochelle"], ["workshopName", "Nasua"],
    ["caseId", "MOM-CASE-01"], ["dutyId", "LR-DUTY-01"], ["yardId", "NASUA-YARD-01"],
    ["occupationId", "NAS-OCC-01"], ["alliedId", "NAS-ALL-01"], ["dispatchId", "MOM-DISPATCH-01"],
    ["observationId", "MOM-WORK-01"], ["residentId", "MOM-RES-01"],
    ["serviceCaseId", "MOM-SERVICE-02"], ["streetIds", [_clinicId, _shopId]],
    ["streetRoles", [["MOM-RES-01", [0,0], [17,220]], [_clinicId, [25,230], [30,264]], [_shopId, [30,70], [26,104]]]],
    ["driverId", "LR-DUTY-01-A"], ["investigatorId", "LR-DUTY-01-B"], ["carId", "LR-CAR-01"],
    ["offroadId", "NAS-TRUCK-01"], ["mechanicIds", ["NAS-REP-01", "NAS-REP-02"]],
    ["prices", [60, 40]], ["transportId", _transportId],
    ["supplierFallback", [[[9498,13598,0],90], [[9508,13548,0],180], [[9518,13608,0],90]]], ["stagingClass", "B_T_Soldier_F"], ["refugeClass", "I_Soldier_F"],
    ["actors", _actors], ["liaisonIds", _liaisonIds],
    ["districtSites", createHashMapFromArray [["workshop", ["yard", 17, 270]], ["refuge", ["refuge", 6, 270]]]],
    ["equipmentPacks",createHashMapFromArray [
        ["rhsusaf",createHashMapFromArray [
            ["name","RHSUSAF M4 package"],["version",1],["patches",["rhsusf_c_weapons"]],
            ["riflePackage",["rhs_weap_m4a1","rhs_mag_30Rnd_556x45_M855A1_Stanag","rhsusf_acc_ACOG2"]],["fallback","vanilla"]
        ]]
    ]],
    ["kit", ["arifle_MX_F", "30Rnd_65x39_caseless_mag", "optic_Hamr", "U_I_CombatUniform",
        "V_PlateCarrierIA1_dgtl", "H_HelmetIA", "B_AssaultPack_rgr", "FirstAidKit", "ItemRadio"]]
]
