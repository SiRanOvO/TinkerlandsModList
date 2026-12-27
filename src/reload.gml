function ModList_PrepareUnload() {
    // Older mods passed an empty script name for an unused destroy event.
    var _object = asset_get_index("objModInstance");
    var _count = instance_number(_object);
    for (var _i = 0; _i < _count; _i++) {
        var _instance = instance_find(_object, _i);
        if (is_string(_instance.OnDestroy) && _instance.OnDestroy == "") {
            ModInstance.SetEventOnDestroy(_instance, undefined);
        }
    }
}

function ModList_RequestReload() {
    ModList_PrepareUnload();
    variable_global_set("__ML_SNAP__", undefined);
    variable_global_set("__ML_APPLIED__", "");
    variable_global_set("__ML_DISABLED_SCRIPTS__", undefined);
    variable_global_set("__ML_HOOKS__", undefined);
    variable_global_set("__ML_NOOP__", undefined);
    variable_global_set("__ML_RELOADED__", true);
    Mod.ReloadMods();
}
