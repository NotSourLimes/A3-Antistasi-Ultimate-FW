params ["_operation","_role"];
private _registry = _operation get "actors";
private _objects = (keys _registry) select {(_registry get _x) # 1 == _role};
(_objects apply {AFW_campaignObjects getOrDefault [_x,objNull]}) select {alive _x && {lifeState _x != "INCAPACITATED"}}
