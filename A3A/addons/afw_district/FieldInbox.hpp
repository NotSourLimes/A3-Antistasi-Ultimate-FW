class RscText;
class RscStructuredText;
class RscButton;
class RscPictureKeepAspect;
class RscListbox;
class RscControlsGroup;

class AFW_FieldInbox {
    idd = 77210;
    movingEnable = 0;
    enableSimulation = 1;

    class controlsBackground {
        class Panel : RscText {
            x = "safeZoneX + safeZoneW * 0.5 - safeZoneH * 0.37";
            y = "safeZoneY + safeZoneH * 0.165";
            w = "safeZoneH * 0.74";
            h = "safeZoneH * 0.67";
            colorBackground[] = {0.055, 0.085, 0.075, 0.98};
        };
        class Mark : RscPictureKeepAspect {
            x = "safeZoneX + safeZoneW * 0.5 - safeZoneH * 0.35";
            y = "safeZoneY + safeZoneH * 0.183";
            w = "safeZoneH * 0.048";
            h = "safeZoneH * 0.048";
            text = "\x\a3a\addons\afw_district\branding\pmc\pmc_mark_ca.paa";
        };
        class Title : RscText {
            x = "safeZoneX + safeZoneW * 0.5 - safeZoneH * 0.29";
            y = "safeZoneY + safeZoneH * 0.183";
            w = "safeZoneH * 0.70";
            h = "safeZoneH * 0.05";
            sizeEx = "safeZoneH * 0.037";
            colorText[] = {0.87, 0.93, 0.88, 1};
            text = "$STR_AFW_R06_TABLET_TITLE";
        };
    };

    class controls {
        class Scroll : RscControlsGroup {
            x = "safeZoneX + safeZoneW * 0.5 - safeZoneH * 0.35";
            y = "safeZoneY + safeZoneH * 0.245";
            w = "safeZoneH * 0.70";
            h = "safeZoneH * 0.39";
            class controls {
                class Body : RscStructuredText {
                    idc = 1001;
                    x = 0;
                    y = 0;
                    w = "safeZoneH * 0.66";
                    h = "safeZoneH * 0.39";
                    size = "safeZoneH * 0.022";
                };
            };
        };
        class LocalActions : RscButton {
            x = "safeZoneX + safeZoneW * 0.5 - safeZoneH * 0.35";
            y = "safeZoneY + safeZoneH * 0.645";
            w = "safeZoneH * 0.28";
            h = "safeZoneH * 0.043";
            sizeEx = "safeZoneH * 0.022";
            text = "Local actions";
            action = "['field'] call AFW_fnc_opsMenu";
        };
        class Supplier : LocalActions {
            x = "safeZoneX + safeZoneW * 0.5 - safeZoneH * 0.06";
            text = "Supplier & gear";
            action = "['supplier'] call AFW_fnc_opsMenu";
        };
        class MarkHQ : RscButton {
            x = "safeZoneX + safeZoneW * 0.5 - safeZoneH * 0.35";
            y = "safeZoneY + safeZoneH * 0.702";
            w = "safeZoneH * 0.28";
            h = "safeZoneH * 0.043";
            sizeEx = "safeZoneH * 0.022";
            text = "$STR_AFW_R06_MARK_HQ";
            action = "['mapHQ'] call AFW_fnc_tabletAction";
        };
        class MarkJob : MarkHQ {
            idc = 77411;
            x = "safeZoneX + safeZoneW * 0.5 - safeZoneH * 0.06";
            text = "$STR_AFW_R06_MARK_JOB";
            action = "['mapJob'] call AFW_fnc_tabletAction";
        };
        class SoloTools : MarkHQ {
            idc = 77412;
            y = "safeZoneY + safeZoneH * 0.756";
            text = "Solo test tools";
            action = "['solo'] call AFW_fnc_opsMenu";
        };
        class Dispatch : SoloTools {
            idc = 77413;
            x = "safeZoneX + safeZoneW * 0.5 - safeZoneH * 0.06";
            text = "District dispatch";
            action = "['dispatch'] call AFW_fnc_opsMenu";
        };
        class ShareReport : MarkHQ {
            x = "safeZoneX + safeZoneW * 0.5 + safeZoneH * 0.23";
            y = "safeZoneY + safeZoneH * 0.645"; w = "safeZoneH * 0.12";
            text = "Share entry"; action = "['share'] call AFW_fnc_opsMenu";
        };
        class Close : MarkHQ {
            x = "safeZoneX + safeZoneW * 0.5 + safeZoneH * 0.23";
            w = "safeZoneH * 0.12";
            text = "Close";
            action = "closeDialog 0";
        };
    };
};
