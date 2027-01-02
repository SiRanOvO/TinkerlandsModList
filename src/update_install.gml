// A staged ZIP gets its release filename on disk. For the rest of this process
// the manager still sees exactly the names and scripts that the loader started.
function ModList_MoveSettings(_from, _to) {
    if (_from == _to) return;
    var _sections = ["want","alias","added","items"];
    for (var _i = 0; _i < array_length(_sections); _i++) {
        var _s = _sections[_i];
        if (ini_key_exists(_s,_from)) {
            var _saved = ini_read_string(_s,_from,"");
            ini_write_string(_s,_to,_saved);
            ini_key_delete(_s,_from);
        } else ini_key_delete(_s,_to);
    }
    var _folders = ini_read_real("folders","count",0);
    for (var _i = 0; _i <= _folders; _i++) {
        var _s = _i == 0 ? "items" : "folders";
        var _key = _i == 0 ? "_list" : "mods" + string(_i - 1);
        var _names = string_split(ini_read_string(_s,_key,""),"|");
        var _at = ModList_Index(_names,_from);
        if (_at >= 0) {
            if (ModList_Contains(_names,_to)) array_delete(_names,_at,1);
            else _names[_at] = _to;
            ini_write_string(_s,_key,ModList_Join("|",_names));
        }
    }
}

// Defer moving preferences so even edits made after a download follow the new ZIP.
function ModList_NewUpdateSession() {
    var _root = string_replace_all(filename_path(parameter_string(0)),chr(92),"/");
    var _sources = ModList_UpdateSources();
    ini_open("modlist.ini");
    var _auto = ini_read_real("updates","automatic",0) == 1;
    for (var _i = 0; _i < array_length(_sources); _i++) {
        var _id = _sources[_i].repo;
        if (!ini_key_exists("updates",_id)) continue;
        var _parts = string_split(ini_read_string("updates",_id,""),"|");
        if (array_length(_parts) == 3 && filename_name(_parts[0]) == _parts[0] && filename_name(_parts[1]) == _parts[1]) {
            var _dest = _root + "mods/" + _parts[1];
            if (file_exists(_dest) && sha1_file(_dest) == _parts[2] && !file_exists(_root+"mods/"+_parts[0])) {
                ModList_MoveSettings(filename_change_ext(_parts[0],""),filename_change_ext(_parts[1],""));
                ini_key_delete("scan",_parts[0]);
            }
        }
        ini_key_delete("updates",_id);
    }
    ini_close();
    var _tmp = "modlist_updates/";
    if (!directory_exists(_tmp)) directory_create(_tmp);
    var _file = file_find_first(_tmp+"ml-*.part",fa_none);
    while (_file != "") {
        file_delete(_tmp+_file);
        _file = file_find_next();
    }
    file_find_close();
    return {root:_root, sources:_sources, automatic:_auto, rows:[], installed:[], pending:{}, restart:false,
            task:_auto ? "init" : "deferred", active:undefined, tick:0, fallback:false, available:0, failures:0};
}

function ModList_SwitchZip(_u, _r) {
    var _mods = _u.root + "mods/";
    var _src = _mods + _r.path, _dest = _mods + _r.dest;
    var _id = _r.item.spec.repo;
    var _hash = _r.item.target.sha1;
    if (!file_exists(_src) || sha1_file(_src) != _r.digest) return "Changed";
    if (_src != _dest && file_exists(_dest)) return "Duplicate";

    // Stage on the game volume. Neither a partial download nor the backup can
    // appear in the native loader's file enumeration.
    var _dir = _u.root + "mod-backups/ModList/";
    if (!directory_exists(_dir)) directory_create(_dir);
    var _backup = _dir + _id + "-" + _r.ver + "-" + string(get_timer()) + ".zip";
    var _stage = _backup + ".part";
    if (!directory_exists(_dir) || file_exists(_backup) || file_exists(_stage)) return "Write failed";
    file_copy(_u.temp,_stage);
    if (!file_exists(_stage) || sha1_file(_stage) != _hash) {
        if (file_exists(_stage)) file_delete(_stage);
        return "Write failed";
    }
    file_rename(_src,_backup);
    if (file_exists(_src) || !file_exists(_backup)) {
        file_delete(_stage);
        return "Write failed";
    }
    file_rename(_stage,_dest);
    if (!file_exists(_dest)) {
        file_rename(_backup,_src);
        if (file_exists(_stage)) file_delete(_stage);
        return file_exists(_src) ? "Write failed" : "Restore backup";
    }
    if (_r.path != _r.dest) {
        ini_open("modlist.ini");
        ini_write_string("updates",_id,_r.path+"|"+_r.dest+"|"+_hash);
        ini_close();
    }
    variable_struct_set(_u.pending,_r.dest,_r.path);
    _u.restart = true;
    show_debug_message("ModList updated " + _r.path + " -> " + _r.dest + ", backup " + _backup);
    return "Restart";
}
