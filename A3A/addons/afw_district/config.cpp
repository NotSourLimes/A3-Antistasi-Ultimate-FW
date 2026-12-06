class CfgPatches {
    class A3A_afw_district {
        name = "Antistasi Future Warfare District Pilot";
        author = "Antistasi Future Warfare";
        version = 0.2;
        A3A_compatibility[] = {12, 4};
        requiredVersion = 2.20;
        requiredAddons[] = {"A3A_core"};
        units[] = {};
        weapons[] = {};
    };
};

class CfgFunctions {
    class AFW {
        class District {
            file = "\x\a3a\addons\afw_district\functions";
            class setup {};
            class start {};
            class anchors {};
            class terrainProfile {};
            class fieldContractActor {};
            class issueKit {};
            class acceptJob {};
            class clinicRefill {};
            class priorityRoad {};
            class freightAction {};
            class contractRows {};
            class soloTools {};
            class prioritySites {};
            class priorityRequest {};
            class priorityTick {};
            class priorityView {};
            class fieldIssue {};
            class restoreIssue {};
            class fittingDraft {};
            class rhsReady {};
            class openLedger {};
            class postCredits {};
            class supply {};
            class liaison {};
            class workSite {};
            class checkpoint {};
            class cloneSave {};
            class materialize {};
            class orders {};
            class groupUnits {};
            class refugeCrew {};
            class logDuty {};
            class logNasua {};
            class witnessEvidence {};
            class watchMomea {};
            class recordObservation {};
            class dispatchSummary {};
            class showInbox {};
            class step {};
            class repair {};
            class nasuaTick {};
            class tryHold {};
            class repairText {};
            class pickupBay {};
            class bayGeometry {};
            class placeSupply {};
            class supplyFault {};
            class logCheckpoint {};
            class streetInit {};
            class streetTalk {};
            class streetNote {};
            class streetTick {};
            class transportTick {};
            class districtTurn {};
            class hud {};
            class supplierView {};
            class locate {};
            class settle {};
            class publish {};
            class request {};
            class applyRequest {};
            class campaignProfile {};
            class campaignDistrict {};
            class fieldRoute {};
            class travelField {};
            class tabletAction {};
            class assembly {};
            class depotCrew {};
            class depotWorld {};
            class depotTick {};
            class serviceTick {};
            class roadRecovery {};
            class servicePolice {};
            class liaisonDuty {};
            class serviceCheckpoint {};
            class serviceRequest {};
            class opsOptions {};
            class opsMenu {};
            class opsSelect {};
            class assemblySite {};
            class assemblyBackers {};
            class islandPractice {};
            class campaignLog {};
            class campaignInit {};
            class withdrawalTick {};
            class departureDuty {};
            class shelterRelief {};
            class departureSnapshot {};
            class withdrawalAudit {};
            class campaignLegacy {};
            class campaignCommit {};
            class campaignReview {};
            class campaignDuty {};
            class campaignActors {};
            class campaignFinish {};
            class campaignBegin {};
            class campaignField {};
            class campaignLiving {};
            class campaignView {};
            class campaignRequest {};
            class campaignPractice {};
            class campaignWorld {};
            class campaignTick {};
            class campaignCheckpoint {};
            class campaignClient {};
            class client { postInit = 1; };
        };
    };
};

#include "FieldInbox.hpp"
#include "Operations.hpp"
class CfgMissions {
    class MPMissions {
        class AFW_Fitting {
            briefingName = "AFW - PMC Fitting Room";
            directory = "x\a3a\addons\afw_district\AFW_Fitting.Tanoa";
        };
    };
};

class CfgDebriefing { class AFW_PresetMismatch { title = "AFW equipment preset mismatch"; description = "Load the same optional equipment packs as the host, or have everyone launch the baseline preset."; }; };
