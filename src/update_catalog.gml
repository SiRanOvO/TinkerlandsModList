// Only use known release fingerprints. A filename or a display alias is not an identity.
function ModList_UpdateSources() {
    return @UPDATE_SOURCES@;
}

function ModList_BundledIndex() {
    return json_parse(@UPDATE_INDEX@);
}

function ModList_Newer(_target, _installed) {
    var _a = ModList_Version(_target), _b = ModList_Version(_installed);
    for (var _i = 0; _i < 3; _i++) {
        if (_a[_i] != _b[_i]) return _a[_i] > _b[_i];
    }
    return false;
}

function ModList_IndexValid(_data, _sources) {
    if (!is_struct(_data) || variable_struct_get(_data,"schema") != 1) return false;
    var _mods = variable_struct_get(_data,"mods");
    if (!is_array(_mods) || array_length(_mods) != array_length(_sources)) return false;
    for (var _i = 0; _i < array_length(_mods); _i++) {
        var _p = _mods[_i];
        if (!is_struct(_p) || variable_struct_get(_p,"repo") != _sources[_i].repo) return false;
        if (is_undefined(ModList_Version(variable_struct_get(_p,"version")))) return false;
        var _size = variable_struct_get(_p,"size"), _sum = variable_struct_get(_p,"sha1");
        if (!is_real(_size) || _size <= 0 || !is_string(_sum) || string_length(_sum) != 40) return false;
        var _older = variable_struct_get(_p,"history");
        if (!is_array(_older)) return false;
        for (var _j = 0; _j < array_length(_older); _j++) {
            var _pair = _older[_j];
            if (!is_array(_pair) || array_length(_pair) != 2 || !is_string(_pair[0]) || string_length(_pair[0]) != 40
                || is_undefined(ModList_Version(_pair[1]))) return false;
        }
    }
    return true;
}

function ModList_ReadIndex(_file, _sources) {
    var _f = file_text_open_read(_file);
    if (_f == -1) return undefined;
    var _text = "";
    while (!file_text_eof(_f)) {
        _text += file_text_read_string(_f);
        file_text_readln(_f);
    }
    file_text_close(_f);
    if (string_char_at(_text,1) != "{" || string_char_at(_text,string_length(_text)) != "}") return undefined;
    try {
        var _data = json_parse(_text);
        if (ModList_IndexValid(_data,_sources)) return _data;
    } catch (_error) {
        show_debug_message("ModList: invalid update catalogue");
    }
    return undefined;
}

function ModList_Installed(_u, _fileList) {
    var _result = [];
    var _cache = variable_global_get("__ML_SCAN__");
    for (var _i = 0; _i < array_length(_fileList); _i++) {
        var _name = _fileList[_i];
        if (!is_string(_name) || string_lower(filename_ext(_name)) != ".zip" || filename_name(_name) != _name) continue;
        var _found = variable_struct_get(_cache, _name);
        var _hash = is_struct(_found) ? _found.digest : sha1_file(_u.root + "mods/" + _name);
        array_push(_result, {file:_name, digest:_hash});
    }
    return _result;
}

function ModList_UpdateRows(_u, _index) {
    var _byHash = {};
    for (var _i = 0; _i < array_length(_index.mods); _i++) {
        var _entry = _index.mods[_i];
        var _item = {spec:_u.sources[_i], target:_entry, matches:0};
        variable_struct_set(_byHash, _entry.sha1, [_item, _entry.version]);
        for (var _j = 0; _j < array_length(_entry.history); _j++) {
            var _old = _entry.history[_j];
            variable_struct_set(_byHash, _old[0], [_item, _old[1]]);
        }
    }
    var _rows = [];
    for (var _i = 0; _i < array_length(_u.installed); _i++) {
        var _local = _u.installed[_i];
        var _hit = variable_struct_get(_byHash, _local.digest);
        if (!is_array(_hit)) continue;
        var _item = _hit[0];
        _item.matches++;
        if (_item.matches > 1) continue;
        var _dst = _item.spec.prefix + _item.target.version + ".zip";
        var _state = ModList_Newer(_item.target.version, _hit[1]) ? "Update" : "Current";
        array_push(_rows, {item:_item, path:_local.file, digest:_local.digest, ver:_hit[1], dest:_dst, status:_state});
    }
    _u.rows = [];
    for (var _pass = 0; _pass < 2; _pass++) {
        for (var _i = 0; _i < array_length(_rows); _i++) {
            var _r = _rows[_i];
            if (_r.item.matches > 1) _r.status = "Duplicate";
            if ((_pass == 0) == (_r.status == "Update")) array_push(_u.rows, _r);
        }
    }
}
