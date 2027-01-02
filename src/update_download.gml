function ModList_Fetch(_u,_url,_type) {
    var _now = get_timer();
    _u.task = _type;
    _u.temp = "modlist_updates/ml-" + string(_now) + ".part";
    _u.last = -1;
    _u.tick = _now + 250000;
    _u.deadline = _now + (_type == "index" ? 12000000 : 25000000);
    http_get_file(_url,_u.temp);
}

function ModList_CheckUpdates(_u) {
    if (_u.restart || (_u.task != "init" && _u.task != "")) return;
    ModList_Fetch(_u,"https://raw.githubusercontent.com/SiRanOvO/TinkerlandsModList/main/updates.json","index");
}

function ModList_UpdateEligible(_r) {
    return _r.status == "Update" || _r.status == "Download failed" || _r.status == "Write failed" || _r.status == "Invalid file";
}

function ModList_NextDownload(_u) {
    _u.active = undefined;
    _u.task = "";
    _u.available = 0;
    _u.failures = 0;
    for (var _i = 0; _i < array_length(_u.rows); _i++) {
        var _r = _u.rows[_i];
        if (_r.status == "Queued" && _u.task == "") {
            _r.status = "Downloading";
            _u.active = _r;
            var _url = "https://github.com/SiRanOvO/" + _r.item.spec.repo + "/releases/download/v" + _r.item.target.version + "/" + _r.dest;
            _u.retry = _url + "?download=1";
            ModList_Fetch(_u,_url,"zip");
        }
        if (ModList_UpdateEligible(_r)) _u.available++;
        if (_r.status != "Update" && _r.status != "Current" && _r.status != "Queued"
            && _r.status != "Downloading" && _r.status != "Restart") _u.failures++;
    }
}

function ModList_StartUpdates(_u,_row) {
    if (_u.task != "") return;
    for (var _i = 0; _i < array_length(_u.rows); _i++) {
        var _r = _u.rows[_i];
        if ((_row == -1 || _row == _i) && ModList_UpdateEligible(_r)) _r.status = "Queued";
    }
    ModList_NextDownload(_u);
}

function ModList_UpdateTick(_m) {
    var _u = _m.mlUpdates;
    if (_u.task == "" || _u.task == "deferred") return;
    if (_u.task == "init") {
        // The first menu pass populates mlFiles. Reuse the scanner's digests
        // once it has actually visited those packages.
        if (_m.mlFrame == 1 || !_m.mlScanDone) return;
        _u.installed = ModList_Installed(_u,variable_global_get("__MOD_LIST__"));
        ModList_CheckUpdates(_u);
        return;
    }
    var _now = get_timer();
    if (_now < _u.tick) return;
    _u.tick = _now + 250000;
    var _size = -1;
    if (file_exists(_u.temp)) {
        var _file = file_bin_open(_u.temp,0);
        if (_file != -1) {
            _size = file_bin_size(_file);
            file_bin_close(_file);
        }
    }
    // No HTTP completion event is exposed to mod scripts. Only consume a complete
    // catalogue, or exactly the advertised number of bytes with the pinned hash.
    if (_u.task == "zip" && _size > 0 && _size > _u.last) _u.deadline = _now + 90000000;
    var _stable = _size > 0 && _size == _u.last;
    _u.last = _size;
    if (_u.task == "index") {
        if (!_stable && _now < _u.deadline) return;
        var _data = _stable && _size <= 262144 ? ModList_ReadIndex(_u.temp,_u.sources) : undefined;
        _u.fallback = !is_struct(_data);
        if (_u.fallback) _data = ModList_BundledIndex();
        ModList_UpdateRows(_u,_data);
        show_debug_message("ModList catalogue " + (_u.fallback ? "bundled" : "online") + ", matched " + string(array_length(_u.rows)));
    } else {
        var _r = _u.active;
        var _expected = _r.item.target;
        if (_stable && _size == _expected.size) {
            _r.status = sha1_file(_u.temp) == _expected.sha1 ? ModList_SwitchZip(_u,_r) : "Invalid file";
        } else if (_size > _expected.size) _r.status = "Invalid file";
        else if (_now >= _u.deadline && _size <= 0 && _u.retry != "") {
            // A failed connection can leave an empty file. Never reuse its path:
            // GameMaker may still finish the first request asynchronously.
            show_debug_message("ModList: retrying empty download " + _r.dest);
            ModList_Fetch(_u,_u.retry,"zip");
            _u.retry = "";
            return;
        }
        else if (_now >= _u.deadline) _r.status = "Download failed";
        else return;
        if (_r.status != "Restart") show_debug_message("ModList: " + _r.status + " for " + _r.path);
    }
    if (file_exists(_u.temp)) file_delete(_u.temp);
    var _all = _u.task == "index" && _u.automatic;
    _u.task = "";
    if (_all) ModList_StartUpdates(_u,-1);
    else ModList_NextDownload(_u);
}
