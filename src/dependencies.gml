// Optional manifest. Match the archive's own script key, never the filename or its display alias.
function ModList_Version(_text) {
    if (!is_string(_text)) return undefined;
    var _v = string_split(_text, ".");
    if (array_length(_v) != 3) return undefined;
    for (var _i = 0; _i < 3; _i++) {
        var _s = _v[_i];
        if (_s == "" || string_digits(_s) != _s || (string_length(_s) > 1 && string_char_at(_s, 1) == "0")) return undefined;
        _v[_i] = real(_s);
    }
    return _v;
}

function ModList_ReadLink(_dir, _info) {
    var _path = _dir + "siranlib.json";
    if (!file_exists(_path)) return false;
    var _file = file_text_open_read(_path);
    if (_file == -1) return false;
    var _raw = "";
    while (!file_text_eof(_file)) {
        _raw += file_text_read_string(_file);
        file_text_readln(_file);
    }
    file_text_close(_file);
    try {
        var _data = json_parse(_raw);
        if (!is_struct(_data)) return false;
        var _owner = variable_struct_get(_data, "prefix");
        if (!is_string(_owner) || !ModList_Contains(_info.skeys, _owner + "@main")) return false;
        var _provider = _owner == "siranlib", _version = variable_struct_get(_data, "version");
        if (!_provider) {
            var _requires = variable_struct_get(_data, "requires");
            if (!is_struct(_requires) || is_undefined(ModList_Version(_version))) return false;
            _version = variable_struct_get(_requires, "siranlib");
        }
        var _api = variable_struct_get(_data, _provider ? "api" : "needsApi") ?? [];
        var _parts = ModList_Version(_version);
        if (is_undefined(_parts) || !is_array(_api)) return false;
        for (var _i = 0; _i < array_length(_api); _i++) if (!is_string(_api[_i])) return false;
        return {owner:_owner, ver:_version, parts:_parts, api:_api};
    } catch (_error) {
        show_debug_message("ModList invalid siranlib.json in " + string(_info.skeys));
        return false;
    }
}

function ModList_LinkState(_lib, _client) {
    if (!is_struct(_lib)) return "missing";
    var _got = _lib.parts, _need = _client.parts;
    if (_got[0] != _need[0] || _got[1] < _need[1] || (_got[1] == _need[1] && _got[2] < _need[2])) return "version";
    for (var _i = 0; _i < array_length(_client.api); _i++) {
        if (!ModList_Contains(_lib.api, _client.api[_i])) return "api";
    }
    return "linked";
}

function ModList_BindLinks(_m, _scan) {
    var _links = [], _lib = -1;
    for (var _i = 0; _i < array_length(_m.mlFiles); _i++) {
        var _link = variable_struct_get(_scan, _m.mlFiles[_i]).link;
        array_push(_links, _link);
        if (is_struct(_link) && _link.owner == "siranlib") _lib = _lib == -1 ? _i : -2;
    }
    _m.mlLibrary = _lib;
    _m.mlLinks = _links;
    _m.mlClients = [];
    for (var _i = 0; _i < array_length(_links); _i++) {
        var _entry = _links[_i];
        if (!is_struct(_entry) || _entry.owner == "siranlib") continue;
        _entry.state = _lib == -2 ? "duplicate" : ModList_LinkState(_lib >= 0 ? _links[_lib] : undefined, _entry);
        array_push(_m.mlClients, _i);
    }
}

// Apply one selection for a row, a folder or the entire list. Never disable a client's items implicitly.
function ModList_LinkSelection(_m, _names, _enabled) {
    var _lib = _m.mlLibrary;
    if (_lib < 0) return _names;
    var _name = _m.mlNames[_lib];
    var _includesLib = ModList_Contains(_names, _name), _affected = 0;
    if (_enabled && (_includesLib || _m.mlOn[_lib])) return _names;
    if (!_enabled && (!_includesLib || !_m.mlOn[_lib])) return _names;
    for (var _j = 0; _j < array_length(_m.mlClients); _j++) {
        var _i = _m.mlClients[_j];
        if (_m.mlLinks[_i].state != "linked") continue;
        var _selected = ModList_Contains(_names, _m.mlNames[_i]);
        if (_enabled && _selected) {
            _m.mlLinkMessage = "SiRanLib enabled with this mod";
            return array_concat(_names, [_name]);
        }
        if (!_enabled && !_selected && _m.mlOn[_i]) _affected++;
    }
    if (!_affected || (_m.mlConfirmUntil > _m.mlFrame && ModList_Equal(_m.mlConfirmNames, _names))) return _names;
    _m.mlConfirmNames = array_concat([], _names);
    _m.mlConfirmUntil = _m.mlFrame + 180;
    _m.mlAffected = _affected;
    _m.mlMsgT = 0;
    return undefined;
}

// Only remeasure when the displayed state changes. An enabled ZIP can have paused scripts.
function ModList_LinkLabels(_m, _on) {
    var _labels = array_create(array_length(_on), ""), _lib = _m.mlLibrary, _used = 0;
    _m.mlLinkWarnings = array_create(array_length(_on), false);
    for (var _j = 0; _j < array_length(_m.mlClients); _j++) {
        var _i = _m.mlClients[_j], _link = _m.mlLinks[_i];
        var _status = _link.state;
        if (_status == "linked") {
            if (_on[_i]) _used++;
            var _live = variable_global_get("__" + _link.owner + "_SiRanLink");
            if (_on[_i] && is_struct(_live) && _live.status == "content_error") _status = "content";
            else if (_on[_i] && is_struct(_live) && _live.status == "incompatible") _status = "api";
            else if (!_on[_lib]) _status = "off";
        }
        _m.mlLinkWarnings[_i] = _status != "linked" && _on[_i];
        switch (_status) {
            case "duplicate": _labels[_i] = ModList_Text("Duplicate SiRanLib"); break;
            case "missing": _labels[_i] = ModList_Text("Missing SiRanLib") + " " + _link.ver; break;
            case "version": _labels[_i] = ModList_Text("Requires SiRanLib") + " " + _link.ver; break;
            case "api": _labels[_i] = ModList_Text("Update SiRanLib"); break;
            case "off": _labels[_i] = ModList_Text("SiRanLib off"); break;
            case "content": _labels[_i] = ModList_Text("Content error"); break;
            default: _labels[_i] = ModList_Text("Requires SiRanLib");
        }
    }
    if (_lib >= 0) _labels[_lib] = _m.mlLinks[_lib].ver + "  " + ModList_Text("Linked mods") + " " + string(_used);
    return _labels;
}

function ModList_LinkFooter(_m, _hover) {
    if (_m.mlConfirmUntil > _m.mlFrame) {
        draw_set_color(make_color_rgb(255, 201, 108));
        var _notice = ModList_Text(_m.mlAffected == 1 ? "Click again to pause SiRanLib for 1 mod" : "Click again to pause SiRanLib for % mods");
        return string_replace(_notice, "%", string(_m.mlAffected));
    }
    if (_hover >= 0) {
        draw_set_color(c_white);
        return ModList_Label(ModList_DisplayName(_m.mlAliases[_hover]), "", 500);
    }
    return ModList_Text("Shift + F1 - Copy debug txt", _m.mlLocale);
}
