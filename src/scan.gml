function ModList_ScanDb(_folder) {
    var _upper = string_upper(_folder);
    // Preserve lookup priority for plural folder names such as items and enemies.
    var _remove = [1, 2, 0];
    for (var _i = 0; _i < 3; _i++) {
        var _name = string_copy(_upper, 1, string_length(_upper) - _remove[_i]);
        if (variable_global_exists("__DB_" + _name)) return _name;
    }
    return "";
}

function ModList_RecordKey(_path) {
    var _file = file_text_open_read(_path);
    if (_file == -1) return "";
    var _quote = chr(34);
    var _needle = _quote + "key" + _quote;
    var _key = "";
    while (!file_text_eof(_file) && _key == "") {
        var _line = file_text_read_string(_file);
        file_text_readln(_file);
        var _at = string_pos(_needle, _line);
        if (_at == 0) continue;
        var _start = string_pos_ext(_quote, _line, _at + 5);
        if (_start == 0) continue;
        var _end = string_pos_ext(_quote, _line, _start + 1);
        if (_end > _start + 1) _key = string_copy(_line, _start + 1, _end - _start - 1);
    }
    file_text_close(_file);
    return _key;
}

function ModList_OpenArchive(_name, _size, _dir, _digest) {
    if (directory_exists(_dir)) directory_destroy(_dir);
    var _job = {file: _name, paths: [], i: 0, info: {ok: false, size: _size, keys: [], skeys: [], pre: [], digest: _digest, link: false}};
    if (zip_unzip("mods/" + _name, _dir) <= 0) return _job;
    _job.info.ok = true;
    // The native file iterator has a single cursor. Finish the directory pass first.
    var _dirs = [];
    var _folder = file_find_first(_dir + "*", fa_directory);
    while (_folder != "") {
        if (_folder != "." && _folder != ".." && directory_exists(_dir + _folder)) array_push(_dirs, _folder);
        _folder = file_find_next();
    }
    file_find_close();
    for (var _i = 0; _i < array_length(_dirs); _i++) {
        var _db = ModList_ScanDb(_dirs[_i]);
        if (_db == "") continue;
        var _path = _dir + _dirs[_i] + "/";
        var _entry = file_find_first(_path + "*.json", 0);
        while (_entry != "") {
            array_push(_job.paths, [_db, _path + _entry]);
            _entry = file_find_next();
        }
        file_find_close();
    }
    return _job;
}

// A renamed ZIP is still the manager if it contains its stable script key.
function ModList_IsOwnArchive(_scan, _file) {
    if (!is_struct(_scan)) return false;
    var _info = variable_struct_get(_scan, _file);
    return is_struct(_info) && _info.ok && ModList_Contains(_info.skeys, "Modlist@main");
}

function ModList_Scan(_m) {
    var _cache = variable_global_get("__ML_SCAN__");
    if (!is_struct(_cache)) {
        _cache = {};
        variable_global_set("__ML_SCAN__", _cache);
    }
    var _start = get_timer();
    var _dir = "modlist_scan/";
    while (_m.mlScanIndex < array_length(_m.mlFiles) && get_timer() - _start < 3000) {
        var _name = _m.mlFiles[_m.mlScanIndex];
        var _job = _m.mlScanJob;
        if (!is_struct(_job)) {
            // A recreated menu must keep the original ownership table until a
            // cold start. The old ZIP has already been moved into backups.
            if (_m.mlUpdates.restart) {
                var _kept = false;
                for (var _u = 0; _u < array_length(_m.mlUpdates.rows); _u++) {
                    var _row = _m.mlUpdates.rows[_u];
                    if (_row.path == _name && _row.status == "Restart") _kept = true;
                }
                if (_kept) {
                    _m.mlScanIndex++;
                    continue;
                }
            }
            var _size = -1;
            var _file = file_bin_open("mods/" + _name, 0);
            if (_file != -1) {
                _size = file_bin_size(_file);
                file_bin_close(_file);
            }
            var _old = variable_struct_get(_cache, _name);
            if (is_undefined(_old)) {
                ini_open("modlist.ini");
                var _saved = ini_read_string("scan", _name, "");
                ini_close();
                if (_saved != "") {
                    _old = json_parse(base64_decode(_saved));
                    if (is_struct(_old)) variable_struct_set(_cache, _name, _old);
                }
            }
            // A development ZIP can be replaced by one of identical length and name.
            var _digest = _size >= 0 ? sha1_file("mods/" + _name) : "";
            if (_digest != "" && is_struct(_old) && variable_struct_get(_old, "digest") == _digest) {
                _m.mlScanIndex++;
                continue;
            }
            _job = ModList_OpenArchive(_name, _size, _dir, _digest);
            _m.mlScanJob = _job;
            // Decompressing a large ZIP can use a whole frame. Do not also
            // read and parse its largest script in that same frame.
            if (get_timer() - _start >= 3000) return;
        }
        if (_job.i < array_length(_job.paths)) {
            var _entry = _job.paths[_job.i];
            _job.i++;
            var _key = ModList_RecordKey(_entry[1]);
            if (_key == "") continue;
            if (_entry[0] == "SCRIPT") array_push(_job.info.skeys, _key);
            else array_push(_job.info.keys, _entry[0] + "|" + _key);
            var _at = string_pos("@", _key);
            if (_at > 1) {
                var _prefix = string_copy(_key, 1, _at - 1);
                if (!ModList_Contains(_job.info.pre, _prefix)) array_push(_job.info.pre, _prefix);
            }
        } else {
            if (_job.info.ok) _job.info.link = ModList_ReadLink(_dir, _job.info);
            if (directory_exists(_dir)) directory_destroy(_dir);
            variable_struct_set(_cache, _name, _job.info);
            _m.mlScanJob = undefined;
            _m.mlScanIndex++;
            _m.mlScanDirty = true;
        }
    }
    // Even a directory containing only ModList is a completed scan: remembered
    // items belonging to removed archives must still receive stand-ins.
    _m.mlScanDone = _m.mlScanIndex == array_length(_m.mlFiles);
    if (!_m.mlScanDone) return;
    ModList_BindLinks(_m, _cache);
    // Refresh the catalogue before applying saved settings to newly identified ZIPs.
    _m.mlTick = 9999;
    if (!_m.mlScanDirty) return;
    _m.mlScanDirty = false;
    ini_open("modlist.ini");
    ini_section_delete("scan");
    for (var _i = 0; _i < array_length(_m.mlFiles); _i++) {
        var _name = _m.mlFiles[_i];
        ini_write_string("scan", _name, base64_encode(json_stringify(variable_struct_get(_cache, _name))));
    }
    ini_close();
}
