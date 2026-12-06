class AFW_Operations {
    idd = 77211;
    movingEnable = 0;
    enableSimulation = 1;
    class controlsBackground {
        class Panel : RscText {
            x = "safeZoneX + safeZoneW * 0.5 - safeZoneH * 0.41";
            y = "safeZoneY + safeZoneH * 0.16";
            w = "safeZoneH * 0.82";
            h = "safeZoneH * 0.66";
            colorBackground[] = {0.098,0.157,0.141,0.98};
        };
        class Mark : RscPictureKeepAspect {
            x = "safeZoneX + safeZoneW * 0.5 - safeZoneH * 0.388";
            y = "safeZoneY + safeZoneH * 0.177";
            w = "safeZoneH * 0.055";
            h = "safeZoneH * 0.055";
            text = "\x\a3a\addons\afw_district\branding\pmc\pmc_mark_ca.paa";
        };
    };
    class controls {
        class Heading : RscText {
            idc = 1712;
            x = "safeZoneX + safeZoneW * 0.5 - safeZoneH * 0.32";
            y = "safeZoneY + safeZoneH * 0.177";
            w = "safeZoneH * 0.70";
            h = "safeZoneH * 0.055";
            sizeEx = "safeZoneH * 0.029";
            colorText[] = {0.94,0.92,0.85,1};
        };
        class Contracts : RscButton {
            x = "safeZoneX + safeZoneW * 0.5 - safeZoneH * 0.388";
            y = "safeZoneY + safeZoneH * 0.244";
            w = "safeZoneH * 0.186";
            h = "safeZoneH * 0.043";
            sizeEx = "safeZoneH * 0.021";
            text = "Field contracts";
            action = "['operations'] call AFW_fnc_opsMenu";
        };
        class Local : Contracts {
            x = "safeZoneX + safeZoneW * 0.5 - safeZoneH * 0.192";
            text = "Local actions";
            action = "['field'] call AFW_fnc_opsMenu";
        };
        class Liaison : Contracts {
            x = "safeZoneX + safeZoneW * 0.5 + safeZoneH * 0.004";
            text = "Liaison";
            action = "['liaison'] call AFW_fnc_opsMenu";
        };
        class Supplier : Contracts {
            x = "safeZoneX + safeZoneW * 0.5 + safeZoneH * 0.20";
            text = "Supplier & gear";
            action = "['supplier'] call AFW_fnc_opsMenu";
        };
        class Entries : RscListbox {
            idc = 1710;
            x = "safeZoneX + safeZoneW * 0.5 - safeZoneH * 0.388";
            y = "safeZoneY + safeZoneH * 0.307";
            w = "safeZoneH * 0.775";
            h = "safeZoneH * 0.275";
            colorBackground[] = {0.05,0.083,0.07,0.95};
            colorText[] = {0.94,0.92,0.85,1};
            sizeEx = "safeZoneH * 0.022";
        };
        class Detail : RscText {
            idc = 1711;
            style = 16;
            x = "safeZoneX + safeZoneW * 0.5 - safeZoneH * 0.388";
            y = "safeZoneY + safeZoneH * 0.593";
            w = "safeZoneH * 0.775";
            h = "safeZoneH * 0.126";
            colorText[] = {0.94,0.92,0.85,1};
            sizeEx = "safeZoneH * 0.023";
            linespacing = 1;
        };
        class Choose : Contracts {
            idc = 1713;
            y = "safeZoneY + safeZoneH * 0.746";
            text = "Choose";
            action = "call AFW_fnc_opsSelect";
            colorBackground[] = {0.52,0.19,0.10,1};
        };
        class Tablet : Local {
            y = "safeZoneY + safeZoneH * 0.746";
            text = "Field tablet";
            action = "['tablet'] call AFW_fnc_opsMenu";
        };
        class Solo : Liaison {
            idc = 1714;
            y = "safeZoneY + safeZoneH * 0.746";
            text = "Solo test tools";
            action = "['solo'] call AFW_fnc_opsMenu";
        };
        class Close : Supplier {
            y = "safeZoneY + safeZoneH * 0.746";
            text = "Close";
            action = "closeDialog 0";
        };
    };
};
