// The interpreter compiles the database scripts as one source, separated by
// newlines. A function can be registered later or moved to another event slot.
function ModList_ScriptRanges(_scripts, _code) {
    var _ranges = [], _offset = 1, _line = 1;
    for (var _i = 1; _i < array_length(_scripts); _i++) {
        var _row = _scripts[_i];
        if (!is_array(_row) || array_length(_row) <= 4 || !is_string(_row[4])) continue;
        var _body = _row[4], _size = string_length(_body);
        if (string_copy(_code, _offset, _size) != _body) return [];
        _line += string_count(chr(10), _body);
        array_push(_ranges, {last: _line, key: ModList_RowKey(_row)});
        _line++;
        _offset += _size + 1;
    }
    return _ranges;
}

function ModList_RegisteredOwners(_scripts, _callbacks, _map) {
    var _owners = [];
    for (var _i = 0; _i < array_length(_callbacks); _i++) {
        var _fn = _callbacks[_i];
        if (typeof(_fn) != "method") return [];
        var _receiver = method_get_self(_fn);
        if (!is_struct(_receiver)) return [];
        var _script = variable_struct_get(_receiver, "script");
        if (!is_struct(_script)) return [];
        var _pos = variable_struct_get(_script, "pos"), _source = variable_struct_get(_script, "source");
        if (!is_array(_pos) || array_length(_pos) < 3 || !is_struct(_source)) return [];
        if (is_undefined(_map.source)) {
            var _code = variable_struct_get(_source, "code");
            if (!is_string(_code)) return [];
            _map.source = _source;
            _map.ranges = ModList_ScriptRanges(_scripts, _code);
        }
        if (_source != _map.source) return [];
        var _ranges = _map.ranges, _line = _pos[2], _j = 0;
        while (_j < array_length(_ranges) && _line > _ranges[_j].last) _j++;
        if (_j == array_length(_ranges)) return [];
        array_push(_owners, _ranges[_j].key);
    }
    return _owners;
}

function ModList_HookOwners(_scripts, _event) {
    var _owners = [];
    var _pattern = _event + "(";
    for (var _i = 1; _i < array_length(_scripts); _i++) {
        var _row = _scripts[_i];
        if (!is_array(_row) || array_length(_row) <= 4 || !is_string(_row[4])) continue;
        var _code = _row[4];
        var _at = string_pos(_pattern, _code);
        while (_at > 0) {
            var _line = _at;
            while (_line > 1 && string_char_at(_code, _line - 1) != chr(10)) _line--;
            var _prev = _at > 1 ? string_char_at(_code, _at - 1) : "";
            var _identifier = (_prev >= "a" && _prev <= "z") || (_prev >= "A" && _prev <= "Z")
                || (_prev >= "0" && _prev <= "9") || _prev == "_" || _prev == ".";
            if (!_identifier && string_pos("//", string_copy(_code, _line, _at - _line)) == 0)
                array_push(_owners, ModList_RowKey(_row));
            _at = string_pos_ext(_pattern, _code, _at + 1);
        }
    }
    return _owners;
}

function ModList_HookDisabled(_key, _owners, _off, _unknown) {
    if (variable_struct_exists(_owners, _key)) return variable_struct_exists(_off, variable_struct_get(_owners, _key));
    if (array_length(_unknown) == 0) return false;
    var _at = string_pos("@", _key);
    var _prefix = ModList_Normalize(_at > 1 ? string_copy(_key, 1, _at - 1) : _key);
    if (_prefix == "modlist") return false;
    for (var _i = 0; _i < array_length(_unknown); _i++) {
        if (ModList_Belongs(_prefix, _unknown[_i])) return true;
    }
    return false;
}

function ModList_UpdateHooks(_m, _owners, _off, _unknown) {
    var _mod = instance_find(objMod, 0);
    var _scripts = variable_global_get("__DB_SCRIPT");
    if (_mod == noone || !is_array(_scripts)) return;
    var _hk = variable_global_get("__ML_HOOKS__");
    if (!is_struct(_hk)) {
        _hk = {orig: {}, owner: {}, paused: {}, bad: 0};
        variable_global_set("__ML_HOOKS__", _hk);
    }
    var _noop = variable_global_get("__ML_NOOP__");
    var _update = variable_global_get("__ML_UPDATE__"), _draw = variable_global_get("__ML_DRAW__");
    var _names = variable_instance_get_names(_mod);
    var _map = {source: undefined};
    _hk.bad = 0;
    for (var _i = 0; _i < array_length(_names); _i++) {
        var _name = _names[_i];
        if (string_copy(_name, 1, 2) != "On") continue;
        var _live = variable_instance_get(_mod, _name);
        if (!is_array(_live)) continue;
        var _size = array_length(_live);
        var _orig = variable_struct_get(_hk.orig, _name);
        if (_size == 0 && !is_array(_orig)) continue;
        var _changed = !is_array(_orig) || array_length(_orig) != _size;
        for (var _j = 0; _j < _size && !_changed; _j++)
            _changed = _live[_j] != _orig[_j] && _live[_j] != _noop;
        if (_changed) {
            var _saved = array_create(_size);
            // A live layer can move to the front of the GUI without changing
            // the relative order of the paused callbacks it passes.
            var _paused = variable_struct_get(_hk.paused, _name), _next = 0;
            for (var _j = 0; _j < _size; _j++) {
                _saved[_j] = _live[_j] == _noop ? _paused[_next++] : _live[_j];
            }
            _orig = _saved;
            variable_struct_set(_hk.orig, _name, _orig);
            var _found = ModList_RegisteredOwners(_scripts, _orig, _map);
            // Keep the previous scanner for native methods without script positions.
            if (_size > 0 && array_length(_found) == 0) _found = ModList_HookOwners(_scripts, _name);
            if (array_length(_found) == _size) variable_struct_set(_hk.owner, _name, _found);
            else variable_struct_remove(_hk.owner, _name);
        }
        var _keys = variable_struct_get(_hk.owner, _name);
        if (!is_array(_keys)) {
            _hk.bad += _size;
            continue;
        }
        var _write = false, _suspended = [];
        for (var _j = 0; _j < _size; _j++) {
            var _callback = _orig[_j];
            // Protect the actual registered functions even when the native event
            // order differs from the inferred order of script owners.
            var _self = _callback == _update || _callback == _draw;
            var _target = !_self && ModList_HookDisabled(_keys[_j], _owners, _off, _unknown) ? _noop : _callback;
            if (_target == _noop) array_push(_suspended, _callback);
            if (_live[_j] == _target) continue;
            _live[_j] = _target;
            _write = true;
        }
        if (_write || _changed) variable_struct_set(_hk.paused, _name, _suspended);
        if (_write) variable_instance_set(_mod, _name, _live);
    }
    _m.mlNote = _hk.bad > 0 ? string(_hk.bad) + " hook(s) could not be matched to a mod" : "";
}
