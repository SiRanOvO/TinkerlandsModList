// ModList v@VERSION@ by obfy
variable_global_set("__ML_UPDATE__", function()
{
	if (!instance_exists(objMenuMain)) return;
	var _m = ModInstance.Find("ModList");
	if (!ModInstance.Exists(_m))
	{
		_m = ModInstance.Create("ModList", undefined, undefined, undefined, undefined, undefined);
	}
	if (!variable_instance_exists(_m, "mlReady"))
	{
		_m.mlReady = true;
		if (!variable_global_exists("__ML_RELEASES__")) variable_global_set("__ML_RELEASES__", ModList_NewUpdateSession());
		_m.mlUpdates = variable_global_get("__ML_RELEASES__");
		_m.mlUpdatePage = false;
		_m.mlOpen = true;
		_m.mlNames = [];
		_m.mlFiles = [];
		_m.mlOn = [];
		_m.mlLibrary = -1;
		_m.mlClients = [];
		_m.mlLinkLabels = [];
		_m.mlLinkWarnings = [];
		_m.mlConfirmUntil = 0;
		_m.mlLinkMessage = "";
		_m.mlLabels = [];
		_m.mlTick = 9999;
		_m.mlFlash = "";
		_m.mlFlashT = 0;
		_m.mlDebugT = 0;
		_m.mlMsg = "";
		_m.mlMsgT = 0;
		_m.mlErr = "";
		_m.mlNote = "";
		_m.mlForce = false;
		_m.mlCool = 0;
		_m.mlClicked = false;
		_m.mlFolders = [];
		_m.mlSec = 0;
		_m.mlScroll = 0;
		_m.mlView = [];
		_m.mlViewDirty = true;
		_m.mlFolderEdit = false;
		_m.mlEdit = "";
		_m.mlEditKey = "";
		_m.mlEditText = "";
		_m.mlPop = -1;
		_m.mlPopY = 0;
		_m.mlLastClick = -100;
		_m.mlFrame = 0;
		_m.mlBackT = 0;
		_m.mlDelMod = "";
		_m.mlDelModT = 0;
		_m.mlLastTarget = "";
		_m.mlDelArm = 0;

		ini_open("modlist.ini");
		_m.mlSec = ini_read_real("ui", "section", 0);
		_m.mlOpen = ini_read_real("ui", "open", 1) == 1;
		_m.mlPX = ini_read_real("ui", "x", 16);
		_m.mlPY = ini_read_real("ui", "y", 16);
		_m.mlHdrDown = false;
		_m.mlHdrMoved = false;
		_m.mlDownX = 0;
		_m.mlDownY = 0;
		_m.mlSbDrag = false;
		_m.mlSbOff = 0;
		_m.mlSort = ini_read_real("ui", "sort", 0);
		_m.mlAdded = [];
		_m.mlSortKey = [];
		_m.mlItemsSaved = false;
		_m.mlScanJob = undefined;
		_m.mlScanIndex = 0;
		_m.mlScanDirty = false;
		_m.mlScanDone = false;
		_m.mlPopBar = undefined;
		_m.mlPopDrag = false;
		_m.mlPopOff = 0;
		var _fc = ini_read_real("folders", "count", 0);
		for (var _fi = 0; _fi < _fc; _fi++)
		{
			var _fl = ini_read_string("folders", "mods" + string(_fi), "");
			array_push(_m.mlFolders, { name : ini_read_string("folders", "name" + string(_fi), "Folder"), mods : (_fl == "") ? [] : string_split(_fl, "|") });
		}
		ini_close();
	}
	// Rebuild measured labels immediately when the game language changes.
	var _locale = ModList_Language();
	if (!variable_instance_exists(_m, "mlLocale") || _m.mlLocale != _locale)
	{
		_m.mlLocale = _locale;
		_m.mlTick = 9999;
	}
	_m.mlFrame += 1;
	if (_m.mlDelModT > 0)
	{
		_m.mlDelModT -= 1;
		if (_m.mlDelModT <= 0)
		{
			_m.mlDelMod = "";
		}
	}
	if (is_undefined(variable_global_get("__ML_NOOP__")))
	{
		variable_global_set("__ML_NOOP__", function() {});
	}
	if (variable_global_exists("__ML_RELOADED__") && variable_global_get("__ML_RELOADED__"))
	{
		variable_global_set("__ML_RELOADED__", false);
		_m.mlMsg = "Mods applied";
		_m.mlMsgT = 210;
		_m.mlCool = 120;
	}

	if (_m.mlFlashT > 0)
	{
		_m.mlFlashT -= 1;
	}
	if (_m.mlCool > 0)
	{
		_m.mlCool -= 1;
	}
	if (_m.mlDelArm > 0)
	{
		_m.mlDelArm -= 1;
	}


	// @SAVE_WARNING@

	if (_m.mlViewDirty) {
		if (_m.mlSec < 0 || _m.mlSec > array_length(_m.mlFolders)) _m.mlSec = 0;
		if (_m.mlSec == 0) _m.mlFolderEdit = false;
		_m.mlView = ModList_View(_m, _m.mlSec > 0);
		_m.mlScroll = clamp(_m.mlScroll, 0, max(0, array_length(_m.mlView) - 10));
		_m.mlViewDirty = false;
	}
	var _press = mouse_check_button_pressed(mb_left);
	var _up = mouse_wheel_up();
	var _down = mouse_wheel_down();
	if (_press || _up || _down || _m.mlHdrDown || _m.mlSbDrag || _m.mlEdit != "")
		ModList_Input(_m, device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _press, mouse_check_button(mb_left), _up, _down);

	// The room can recreate its placed menu with the same numeric instance ID.
	if (!variable_instance_exists(_mm, "mlCatalogChecked")) {
		_mm.mlCatalogChecked = true;
		_m.mlTick = 9999;
		_m.mlLastTarget = "";
	}
	if (!_m.mlScanDone) ModList_Scan(_m);
	ModList_UpdateTick(_m);

	_m.mlTick += 1;
	if (_m.mlTick < 30) return;
	_m.mlTick = 0;

	var _names = [];
	var _files = [];
	var _on = [];
	var _added = [];
	var _foundSelf = false;
	var _scan = variable_global_get("__ML_SCAN__");
	var _aliases = [];
	var _loadedAll = variable_global_get("__MOD_LIST__");
	if (!is_array(_loadedAll)) _loadedAll = [];
	var _skipExt = ["txt", "ini", "md", "png", "jpg", "jpeg", "gif", "json", "log", "bat", "cmd", "exe", "dll", "url", "lnk", "rar", "7z", "off", "bak"];
	var _fn0 = file_find_first("mods/*", fa_none);
	ini_open("modlist.ini");
	while (_fn0 != "")
	{
		// Keep the old catalogue in memory until the loader starts a new process.
		if (_m.mlUpdates.restart) {
			var _original = variable_struct_get(_m.mlUpdates.pending,_fn0);
			if (is_string(_original)) _fn0 = _original;
		}
		var _low = string_lower(_fn0);
		var _base = "";
		var _dot = string_last_pos(".", _low);
		var _ext = (_dot > 0) ? string_copy(_low, _dot + 1, string_length(_low) - _dot) : "";
		// .zip and .mod are both zips, and some mods come with no extension at all
		if (_ext == "zip" || _ext == "mod")
		{
			_base = string_copy(_fn0, 1, _dot - 1);
		}
		else if (ModList_Contains(_loadedAll, _fn0) || !ModList_Contains(_skipExt, _ext))
		{
			_base = _fn0;
		}
		if (_base != "")
		{
			if (string_pos("modlist", _low) == 1 || ModList_IsOwnArchive(_scan, _fn0))
			{
				_foundSelf = true;
				if (ini_key_exists("want", _base)) ini_key_delete("want", _base);
			}
			else if (!ModList_Contains(_names, _base))
			{
				var _want = ini_read_string("want", _base, "");
				array_push(_names, _base);
				array_push(_files, _fn0);
				array_push(_aliases, ini_read_string("alias", _base, _base));
				array_push(_on, _want != "off");
				var _ad = ini_read_real("added", _base, -1);
				if (_ad < 0)
				{
					_ad = ini_read_real("ui", "added", 0) + 1;
					ini_write_real("ui", "added", _ad);
					ini_write_real("added", _base, _ad);
				}
				array_push(_added, _ad);
			}
		}
		_fn0 = file_find_next();
	}
	file_find_close();
	ini_close();
	if (array_length(_names) == 0 && !_foundSelf)
	{
		_m.mlErr = "Could not read the mods folder";
		return;
	}
	_m.mlErr = "";

	var _loaded = _loadedAll;
	var _needReload = [];
	var _anyReload = false;
	for (var _a = 0; _a < array_length(_names); _a++)
	{
		var _nr = _on[_a] && !ModList_Contains(_loaded, _files[_a]);
		array_push(_needReload, _nr);
		if (_nr)
		{
			_anyReload = true;
		}
	}
	var _filesChanged = !ModList_Equal(_m.mlFiles, _files);
	if (_filesChanged) {
		if (is_struct(_m.mlScanJob) && directory_exists("modlist_scan/")) directory_destroy("modlist_scan/");
		_m.mlScanJob = undefined;
		_m.mlScanIndex = 0;
		_m.mlScanDone = false;
		_m.mlItemsSaved = false;
		_m.mlConfirmUntil = 0;
	}
	var _badges = _m.mlScanDone && (_m.mlLibrary >= 0 || array_length(_m.mlClients) > 0)
		? ModList_LinkLabels(_m, _on) : [];
	var _font = ModList_Font();
	if (_filesChanged || !ModList_Equal(_m.mlLinkLabels, _badges) || !variable_instance_exists(_m, "mlAliases") || !ModList_Equal(_m.mlAliases, _aliases)
		|| !ModList_Equal(_m.mlPending, _needReload) || _m.mlLabelLocale != _locale || _m.mlLabelFont != _font) {
		var _before = draw_get_font();
		draw_set_font(_font);
		_m.mlLabels = [];
		_m.mlLinkLabels = _badges;
		_m.mlSortKey = [];
		for (var _i = 0; _i < array_length(_aliases); _i++) {
			array_push(_m.mlSortKey, string_lower(_aliases[_i]));
			var _display = ModList_DisplayName(_aliases[_i]);
			var _tag = _i < array_length(_badges) ? _badges[_i] : "";
			var _space = _tag == "" ? 262 : 252 - string_width(_tag) * 0.37;
			array_push(_m.mlLabels, ModList_Label(_display, _needReload[_i] ? ModList_Text("  (loading...)") : "", _space));
		}
		draw_set_font(_before);
		_m.mlAliases = _aliases;
		_m.mlPending = _needReload;
		_m.mlLabelLocale = _locale;
		_m.mlLabelFont = _font;
		_m.mlViewDirty = true;
	}
	if (!ModList_Equal(_m.mlAdded, _added)) _m.mlViewDirty = true;
	_m.mlNames = _names;
	_m.mlFiles = _files;
	_m.mlOn = _on;
	_m.mlAdded = _added;

	// Do not apply saved Off states until ownership has been resolved.
	if (!_m.mlScanDone) return;
	if (!is_struct(_scan)) _scan = {};

	// mod was never loaded, have to reload everything
	if (_anyReload && !_m.mlUpdates.restart && (_m.mlCool <= 0 || _m.mlForce))
	{
		_m.mlCool = 120;
		_m.mlForce = false;
		ModList_RequestReload();
		return;
	}
	_m.mlForce = false;

	var _listKey = string(_loaded);
	var _snap = variable_global_get("__ML_SNAP__");
	if (is_struct(_snap) && _snap.list != _listKey) {
		_snap = undefined;
		variable_global_set("__ML_SNAP__", undefined);
		variable_global_set("__ML_APPLIED__", "");
	}
	var _off = [];
	var _offPat = [];
	var _offZips = [];
	var _kOwn = {};
	var _sOwn = {};
	var _offF = {};
	var _hasOff = ModList_Contains(_on, false);
	var _offDb = {};
	for (var _z = 0; _z < array_length(_names); _z++)
	{
		var _inf = variable_struct_exists(_scan, _files[_z]) ? variable_struct_get(_scan, _files[_z]) : undefined;
		var _known = is_struct(_inf) && _inf.ok;
		if (!_on[_z])
		{
			variable_struct_set(_offF, _files[_z], true);
			array_push(_off, _files[_z]);
			if (!_known) array_push(_offZips, ModList_Normalize(_names[_z]));
		}
		if (_known && _hasOff)
		{
			for (var _kq = 0; _kq < array_length(_inf.keys); _kq++) variable_struct_set(_kOwn, _inf.keys[_kq], _files[_z]);
			for (var _kr = 0; _kr < array_length(_inf.skeys); _kr++) variable_struct_set(_sOwn, _inf.skeys[_kr], _files[_z]);
			if (!_on[_z])
			{
				for (var _kd = 0; _kd < array_length(_inf.keys); _kd++)
				{
					var _kbar = string_pos("|", _inf.keys[_kd]);
					if (_kbar > 1) variable_struct_set(_offDb, string_copy(_inf.keys[_kd], 1, _kbar - 1), true);
				}
				for (var _ks = 0; _ks < array_length(_inf.pre); _ks++)
				{
					if (!ModList_Contains(_offPat, _inf.pre[_ks] + "@")) array_push(_offPat, _inf.pre[_ks] + "@");
				}
			}
		}
	}
	var _phAll = ModList_Placeholders(_m, _scan);
	var _filtering = array_length(_off) > 0 || array_length(_phAll) > 0;
	if (_filtering && !is_struct(_snap)) {
		_snap = ModList_Snapshot(_listKey);
		variable_global_set("__ML_SNAP__", _snap);
	}
	// a mod we couldn't open still gets matched by its name
	for (var _p = 0; array_length(_offZips) > 0 && _p < array_length(_snap.prefixes); _p++)
	{
		var _np = ModList_Normalize(_snap.prefixes[_p]);
		for (var _oz = 0; _oz < array_length(_offZips); _oz++)
		{
			if (ModList_Belongs(_np, _offZips[_oz]) && !ModList_Contains(_offPat, _snap.prefixes[_p] + "@")) array_push(_offPat, _snap.prefixes[_p] + "@");
		}
	}
	// This section runs only after the scan has completed.
	var _offKey = string(_off) + string(_offPat) + string(_phAll);
	var _apply = variable_global_get("__ML_APPLIED__") != _offKey;
	if (_apply)
	{
		// Clients and providers can both stop ticking. Expose the applied switches by script key.
		var _disabled = {};
		for (var _i = 0; _i < array_length(_off); _i++) {
			var _info = variable_struct_get(_scan, _off[_i]);
			if (!is_struct(_info) || !_info.ok) continue;
			for (var _j = 0; _j < array_length(_info.skeys); _j++) variable_struct_set(_disabled, _info.skeys[_j], true);
		}
		variable_global_set("__ML_DISABLED_SCRIPTS__", _disabled);
		var _changedDb = false;
		for (var _b = 0; is_struct(_snap) && _b < array_length(_snap.dbs); _b++)
		{
			var _sd = _snap.dbs[_b];
			// Missing items alone never require scanning vanilla rows for mod references.
			if (array_length(_offPat) > 0) ModList_NativeRefs(_sd);
			// leave dbs alone that nothing disabled touches (and that weren't changed last time)
			var _needs = variable_struct_exists(_offDb, _sd.up) || (array_length(_offPat) > 0 && (array_length(_sd.arr) > _sd.cnt + 1 || array_length(_sd.vidx) > 0)) || (_sd.up == "ITEM" && array_length(_phAll) > 0);
			if (!_needs && !_sd.dirty) continue;
			_sd.dirty = _needs;
			_changedDb = true;
			var _src0 = _sd.arr;
			var _cnt0 = _sd.cnt;
			var _len0 = array_length(_src0);
			var _vl = min(_cnt0 + 1, _len0);
			var _new = array_create(_vl, 0);
			array_copy(_new, 0, _src0, 0, _vl);
			var _orig = variable_global_get("__DB_" + _sd.up + "_ORIGINAL");
			// mods that change a vanilla entry (same key, no prefix) get the original back
			if (is_array(_orig) && variable_struct_exists(_offDb, _sd.up))
			{
				for (var _vr = 0; _vr < _vl; _vr++)
				{
					var _vk = ModList_RowKey(_src0[_vr]);
					if (_vk == "") continue;
					var _vo = ModList_Owner(_kOwn, _sd.up, _vk);
					if (!is_undefined(_vo) && variable_struct_exists(_offF, _vo) && _vr < array_length(_orig)) _new[_vr] = _orig[_vr];
				}
			}
			if (array_length(_offPat) > 0)
			{
				for (var _vi = 0; _vi < array_length(_sd.vidx); _vi++)
				{
					var _ix = _sd.vidx[_vi];
					var _ent = _new[_ix];
					if (is_array(_ent) && ModList_HasPrefix(string(_ent), _offPat))
					{
						var _ne = array_create(array_length(_ent), 0);
						array_copy(_ne, 0, _ent, 0, array_length(_ent));
						for (var _f = 0; _f < array_length(_ne); _f++)
						{
							var _fv = _ne[_f];
							if (ModList_HasPrefix(string(_fv), _offPat))
							{
								if (is_array(_fv))
								{
									var _keep = [];
									for (var _fe = 0; _fe < array_length(_fv); _fe++)
									{
										if (!ModList_HasPrefix(string(_fv[_fe]), _offPat))
										{
											array_push(_keep, _fv[_fe]);
										}
									}
									_ne[_f] = _keep;
								}
								else if (is_array(_orig) && _ix < array_length(_orig) && is_array(_orig[_ix]) && _f < array_length(_orig[_ix]))
								{
									_ne[_f] = _orig[_ix][_f];
								}
							}
						}
						_new[_ix] = _ne;
					}
				}
			}
			var _dict2 = (_sd.dname != "") ? variable_global_get(_sd.dname) : undefined;
			if (!is_undefined(_dict2))
			{
				for (var _dd = 0; _dd < array_length(_sd.dkeys); _dd++)
				{
					ds_map_delete(_dict2, _sd.dkeys[_dd]);
				}
			}
			var _spareRows = [];
			for (var _mi = _cnt0 + 1; _mi < _len0; _mi++)
			{
				var _mk = ModList_ModKey(_src0[_mi]);
				var _rkey = ModList_RowKey(_src0[_mi]);
				var _ow = ModList_Owner(_kOwn, _sd.up, _rkey);
				var _drop = (!is_undefined(_ow)) ? variable_struct_exists(_offF, _ow) : (_mk != "" && ModList_HasPrefix(_mk, _offPat));
				// ModList's own spare item slots: they only reserve room, the stand-ins below go there
				if (_sd.up == "ITEM" && (string_pos("Modlist@spare", _mk) == 1 || string_pos("Modlist@spare", _rkey) == 1))
				{
					_drop = true;
					array_push(_spareRows, _src0[_mi]);
					if (!is_undefined(_dict2))
					{
						if (_mk != "") ds_map_delete(_dict2, _mk);
						if (_rkey != "") ds_map_delete(_dict2, _rkey);
					}
				}
				if (!_drop)
				{
					var _me = _src0[_mi];
					var _newIx = array_length(_new);
					array_push(_new, _me);
					if (!is_undefined(_dict2) && _rkey != "" && _rkey != _mk)
					{
						ds_map_set(_dict2, _rkey, _newIx);
					}
					if (!is_undefined(_dict2) && _mk != "")
					{
						ds_map_set(_dict2, _mk, _newIx);
						if (is_array(_me) && is_string(_me[0]) && _me[0] != _mk && string_pos("@", _me[0]) > 0)
						{
							ds_map_set(_dict2, _me[0], _newIx);
						}
					}
				}
			}
			// stand-ins for items whose mod is off or deleted (copied from vanilla Rock, then renamed)
			if (_sd.up == "ITEM" && is_array(_orig) && array_length(_orig) > 3 && is_array(_orig[3]))
			{
				for (var _phi = 0; _phi < array_length(_phAll); _phi++)
				{
					var _phk = _phAll[_phi][0];
					if (!is_undefined(_dict2) && !is_undefined(ds_map_find_value(_dict2, _phk))) continue;
					var _phRow = array_create(array_length(_orig[3]), 0);
					array_copy(_phRow, 0, _orig[3], 0, array_length(_orig[3]));
					_phRow[0] = _phk;
					_phRow[1] = _phk;
					_phRow[2] = "Missing item (" + ModList_DisplayName(_phAll[_phi][1]) + ")";
					// icon: the game's big gold question mark (sprite name or index, matching how the row stores it)
					var _qmSpr = asset_get_index("sprGUIIngameIconQuestionMark");
					if (array_length(_phRow) > 5 && _qmSpr != -1)
					{
						if (is_string(_phRow[5])) _phRow[5] = "sprGUIIngameIconQuestionMark";
						else _phRow[5] = _qmSpr;
					}
					// description, buy and sell price (only touched if they look like those fields)
					if (array_length(_phRow) > 19 && is_string(_phRow[19])) _phRow[19] = "Its mod is turned off, was deleted, or no longer has this item. Safe to throw away.";
					if (array_length(_phRow) > 25 && is_real(_phRow[24]) && is_real(_phRow[25]))
					{
						_phRow[24] = 0;
						_phRow[25] = 0;
					}
					var _phIx = array_length(_new);
					// never make the item list longer than the game loaded it, the game can't
					// handle items past that point (ModList ships spare slots to make room)
					if (_phIx >= _len0) break;
					array_push(_new, _phRow);
					if (!is_undefined(_dict2)) ds_map_set(_dict2, _phk, _phIx);
				}
			}
			// keep the item list exactly as long as the game loaded it: the game sizes other
			// lists by it, so a shorter or longer one crashes it. gaps get blank spare slots
			if (_sd.up == "ITEM")
			{
				var _padN = 0;
				while (array_length(_new) < _len0)
				{
					if (_padN < array_length(_spareRows)) array_push(_new, _spareRows[_padN]);
					else array_push(_new, _new[array_length(_new) - 1]);
					_padN += 1;
				}
			}
			variable_global_set("__DB_" + _sd.up, _new);
		}
		if (_changedDb) {
			var _materials = variable_global_get("__rebuild_material_list");
			var _sets = variable_global_get("__rebuild_set_list");
			if (is_callable(_materials)) _materials();
			if (is_callable(_sets)) _sets();
		}
		variable_global_set("__ML_APPLIED__", _offKey);
	}
	if (_m.mlClicked || (_apply && _hasOff))
	{
		_m.mlMsg = _m.mlLinkMessage == "" ? "Mods applied" : _m.mlLinkMessage;
		_m.mlLinkMessage = "";
		_m.mlMsgT = 210;
	}
	_m.mlClicked = false;

	if (!_filtering && is_struct(_snap))
		variable_global_set("__ML_SNAP__", undefined);
	ModList_UpdateHooks(_m, _sOwn, _offF, _offZips);
});
OnModUpdate(variable_global_get("__ML_UPDATE__"));
