// Compare usable visual evidence before the server records the authored event.
params ["_awake", "_distance", "_facing", "_visibility", "_fog"];
if (!_awake || {_distance > 28} || {_visibility < 0.12} || {_facing < 0.35} || {_fog > 0.75}) exitWith { "" };
if (_visibility >= 0.45 && {_facing >= 0.65} && {_fog <= 0.45}) exitWith { "clear" };
"vague"
