// Return the job owning a roster role. HQ supply is independent of both contracts.
params ["_id", "_spec"];
if ((_spec # 0) == "liaison" || {_id == (AFW_profile get "transportId")}) exitWith { "" };
if ((_spec # 0) in ["occupation", "allies", "repair"] || {_id == (AFW_profile get "offroadId")}) exitWith { "nasua" };
"momea"
