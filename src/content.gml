// Unknown archives historically match in either direction after removing punctuation.
function ModList_Normalize(_name) {
    var _chars = string_lower(_name);
    var _result = "";
    for (var _i = 1; _i <= string_length(_chars); _i++) {
        var _ch = string_char_at(_chars, _i);
        if ((_ch >= "a" && _ch <= "z") || (_ch >= "0" && _ch <= "9")) _result += _ch;
    }
    return _result;
}

function ModList_Belongs(_prefix, _zip) {
    return _prefix != "" && _zip != "" && (string_pos(_prefix, _zip) == 1 || string_pos(_zip, _prefix) == 1);
}

function ModList_RowKey(_row) {
    if (!is_array(_row)) return "";
    if (array_length(_row) > 1 && is_string(_row[1])) return _row[1];
    if (array_length(_row) > 0 && is_string(_row[0])) return _row[0];
    return "";
}

function ModList_ModKey(_row) {
    if (!is_array(_row) || array_length(_row) < 2) return "";
    if (is_string(_row[1]) && string_pos("@", _row[1]) > 1) return _row[1];
    if (is_string(_row[0]) && string_pos("@", _row[0]) > 1) return _row[0];
    return "";
}

function ModList_HasPrefix(_text, _prefixes) {
    for (var _i = 0; _i < array_length(_prefixes); _i++) {
        if (string_pos(_prefixes[_i], _text) > 0) return true;
    }
    return false;
}

function ModList_Owner(_owners, _db, _key) {
    var _full = _db + "|" + _key;
    if (variable_struct_exists(_owners, _full)) return variable_struct_get(_owners, _full);
    return variable_struct_get(_owners, "*|" + _key);
}

function ModList_NativeRefs(_table) {
    if (is_array(_table.vidx)) return _table.vidx;
    var _refs = [];
    var _limit = min(_table.cnt + 1, array_length(_table.arr));
    for (var _v = 0; _v < _limit; _v++) {
        if (string_pos("@", string(_table.arr[_v])) > 0) array_push(_refs, _v);
    }
    _table.vidx = _refs;
    return _refs;
}

function ModList_Snapshot(_list) {
    var _snap = { list: _list, dbs: [], prefixes: [] };
    var _names = variable_global_get("__DBS_NAMES__");
    for (var _i = 0; _i < array_length(_names); _i++) {
        var _up = string_upper(string_replace(_names[_i], "db_", ""));
        var _db = "__DB_" + _up;
        if (_up == "SCRIPT" || !variable_global_exists(_db + "_ORIGINAL_COUNT")) continue;
        var _rows = variable_global_get(_db);
        if (!is_array(_rows)) continue;
        var _cnt = variable_global_get(_db + "_ORIGINAL_COUNT");
        var _len = array_length(_rows);
        for (var _v = _cnt + 1; _v < _len; _v++) {
            var _key = ModList_ModKey(_rows[_v]);
            if (_key == "") continue;
            var _prefix = string_copy(_key, 1, string_pos("@", _key) - 1);
            if (!ModList_Contains(_snap.prefixes, _prefix)) array_push(_snap.prefixes, _prefix);
        }
        var _dname = "__DICTIONARY_DB_" + _up + "__";
        var _dict = variable_global_get(_dname);
        var _keys = [];
        if (is_undefined(_dict) || !ds_exists(_dict, ds_type_map)) _dname = "";
        else if (_len > _cnt + 1) {
            var _key = ds_map_find_first(_dict);
            while (!is_undefined(_key)) {
                var _id = ds_map_find_value(_dict, _key);
                if (is_string(_key) && (string_pos("@", _key) > 0 || (is_real(_id) && _id > _cnt))) array_push(_keys, _key);
                _key = ds_map_find_next(_dict, _key);
            }
        }
        // Database filtering builds a new outer array. The unfiltered rows remain
        // available for restoration without a second array of rows or keys.
        array_push(_snap.dbs, {up: _up, arr: _rows, cnt: _cnt, vidx: undefined,
            dname: _dname, dkeys: _keys, dirty: false});
    }
    return _snap;
}

function ModList_Placeholders(_m, _scan) {
    // A ZIP upgrade changes the filename, not its stable item keys. Never
    // request a missing-item slot for a key supplied by an enabled archive.
    if (_m.mlItemsSaved && ModList_Equal(_m.mlSavedOn,_m.mlOn)) return _m.mlMissing;
    var _live = {};
    for (var _i = 0; _i < array_length(_m.mlFiles); _i++) {
        if (!_m.mlOn[_i]) continue;
        var _info = variable_struct_get(_scan,_m.mlFiles[_i]);
        if (!is_struct(_info) || !_info.ok) continue;
        for (var _j = 0; _j < array_length(_info.keys); _j++) variable_struct_set(_live,_info.keys[_j],true);
    }
    var _off = [];
    var _deleted = [];
    ini_open("modlist.ini");
    var _list = ini_read_string("items", "_list", "");
    var _mods = (_list == "") ? [] : string_split(_list, "|");
    if (_m.mlScanDone && !_m.mlItemsSaved) {
        for (var _i = 0; _i < array_length(_m.mlFiles); _i++) {
            var _info = variable_struct_get(_scan, _m.mlFiles[_i]);
            if (!is_struct(_info) || !_info.ok) continue;
            var _name = _m.mlNames[_i];
            var _keys = [];
            for (var _j = 0; _j < array_length(_info.keys); _j++) {
                var _key = _info.keys[_j];
                if (string_pos("ITEM|", _key) == 1) array_push(_keys, string_delete(_key, 1, 5));
            }
            var _saved = string_split(ini_read_string("items", _name, ""), "|");
            for (var _j = 0; _j < array_length(_saved); _j++) {
                if (_saved[_j] != "" && !ModList_Contains(_keys, _saved[_j])) array_push(_keys, _saved[_j]);
            }
            if (array_length(_keys) == 0) continue;
            ini_write_string("items", _name, ModList_Join("|", _keys));
            if (!ModList_Contains(_mods, _name)) array_push(_mods, _name);
        }
        ini_write_string("items", "_list", ModList_Join("|", _mods));
        _m.mlItemsSaved = true;
    }
    for (var _i = 0; _i < array_length(_mods); _i++) {
        var _name = _mods[_i];
        var _index = ModList_Index(_m.mlNames, _name);
        var _info = (_index < 0) ? undefined : variable_struct_get(_scan, _m.mlFiles[_index]);
        var _keys = string_split(ini_read_string("items", _name, ""), "|");
        for (var _j = 0; _j < array_length(_keys); _j++) {
            var _key = _keys[_j];
            // Older versions could record the manager's own reserve slots as mod items.
            if (_key == "" || string_pos("Modlist@spare_", _key) == 1 || variable_struct_exists(_live,"ITEM|"+_key)) continue;
            if (_index < 0) array_push(_deleted, [_key, _name]);
            else if (!_m.mlOn[_index] || (is_struct(_info) && _info.ok && !ModList_Contains(_info.keys, "ITEM|" + _key)))
                array_push(_off, [_key, _name]);
        }
    }
    ini_close();
    _m.mlSavedOn = array_create(array_length(_m.mlOn));
    array_copy(_m.mlSavedOn,0,_m.mlOn,0,array_length(_m.mlOn));
    _m.mlMissing = array_concat(_off, _deleted);
    return _m.mlMissing;
}
