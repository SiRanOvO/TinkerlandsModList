variable_global_set("__ML_DRAW__", function()
{
	if (!instance_exists(objMenuMain)) return;
	// a world is loading: get out of the way (like the warning window's scroll bar)
	if (instance_exists(objWorldController) || instance_exists(objTransition)) return;
	var _m = ModInstance.Find("ModList");
	if (!ModInstance.Exists(_m) || !variable_instance_exists(_m, "mlReady")) return;

	if (keyboard_check(vk_shift) && keyboard_check_pressed(vk_f1))
	{
		var _lines = ["ModList v@VERSION@ report"];
		array_push(_lines, "mods: " + string(_m.mlNames));
		array_push(_lines, "files: " + string(_m.mlFiles));
		array_push(_lines, "on: " + string(_m.mlOn));
		array_push(_lines, "dependencies: " + string(_m.mlLinkLabels));
		array_push(_lines, "folders: " + string(_m.mlFolders));
		array_push(_lines, "loaded: " + string(variable_global_get("__MOD_LIST__")));
		var _scn = variable_global_exists("__ML_SCAN__") ? variable_global_get("__ML_SCAN__") : undefined;
		if (is_struct(_scn))
		{
			var _sfn = variable_struct_get_names(_scn);
			for (var _sx = 0; _sx < array_length(_sfn); _sx++)
			{
				var _si = variable_struct_get(_scn, _sfn[_sx]);
				array_push(_lines, "  scan " + _sfn[_sx] + ": " + (_si.ok ? (string(array_length(_si.keys)) + " entries, " + string(array_length(_si.skeys)) + " scripts, prefixes " + string(_si.pre)) : "could not open"));
			}
		}
		array_push(_lines, "disabled content: " + string(variable_global_exists("__ML_APPLIED__") ? variable_global_get("__ML_APPLIED__") : ""));
		// every item key ModList remembers, and whether the game can find it right now
		var _rdict = variable_global_exists("__DICTIONARY_DB_ITEM__") ? variable_global_get("__DICTIONARY_DB_ITEM__") : undefined;
		ini_open("modlist.ini");
		var _rl = string_split(ini_read_string("items", "_list", ""), "|");
		for (var _rq = 0; _rq < array_length(_rl); _rq++)
		{
			if (_rl[_rq] == "") continue;
			var _rks = string_split(ini_read_string("items", _rl[_rq], ""), "|");
			for (var _rk2 = 0; _rk2 < array_length(_rks); _rk2++)
			{
				if (_rks[_rk2] == "") continue;
				var _rv = is_undefined(_rdict) ? "no dict" : ds_map_find_value(_rdict, _rks[_rk2]);
				array_push(_lines, "  item " + _rl[_rq] + " / " + _rks[_rk2] + " -> " + string(_rv));
			}
		}
		ini_close();
		array_push(_lines, "scan done " + string(_m.mlScanDone) + " | items saved " + string(_m.mlItemsSaved));
		// anything else the game keeps per item (its size should match the item list)
		var _gnm = variable_instance_get_names(global);
		for (var _gq = 0; _gq < array_length(_gnm); _gq++)
		{
			var _gv = variable_global_get(_gnm[_gq]);
			if (is_array(_gv) && array_length(_gv) >= 2030 && array_length(_gv) <= 2060) array_push(_lines, "  per-item array " + _gnm[_gq] + " = " + string(array_length(_gv)));
			else if (is_struct(_gv))
			{
				var _gsn = variable_struct_get_names(_gv);
				for (var _gs = 0; _gs < array_length(_gsn); _gs++)
				{
					var _gsv = variable_struct_get(_gv, _gsn[_gs]);
					if (is_array(_gsv) && array_length(_gsv) >= 2030 && array_length(_gsv) <= 2060) array_push(_lines, "  per-item array " + _gnm[_gq] + "." + _gsn[_gs] + " = " + string(array_length(_gsv)));
				}
			}
		}
		var _sn = variable_global_exists("__ML_SNAP__") ? variable_global_get("__ML_SNAP__") : undefined;
		if (!is_struct(_sn)) _sn = ModList_Snapshot(string(variable_global_get("__MOD_LIST__")));
		{
			array_push(_lines, "content prefixes: " + string(_sn.prefixes));
			for (var _i = 0; _i < array_length(_sn.dbs); _i++)
			{
				var _d = _sn.dbs[_i];
				var _cur = variable_global_get("__DB_" + _d.up);
				array_push(_lines, "  " + _d.up + ": " + string(array_length(_d.arr)) + " -> " + string(array_length(_cur)) + "  vanilla refs " + string(ModList_NativeRefs(_d)));
			}
		}
		var _hk = variable_global_exists("__ML_HOOKS__") ? variable_global_get("__ML_HOOKS__") : undefined;
		if (is_struct(_hk))
		{
			var _ev = variable_struct_get_names(_hk.owner);
			for (var _j = 0; _j < array_length(_ev); _j++)
			{
				array_push(_lines, "  " + _ev[_j] + ": " + string(variable_struct_get(_hk.owner, _ev[_j])));
			}
			array_push(_lines, "  unmatched hooks: " + string(_hk.bad));
		}
		array_push(_lines, "error: " + _m.mlErr + " | note: " + _m.mlNote);
		clipboard_set_text(ModList_Join("\n", _lines) + "\n");
		_m.mlDebugT = 300;
	}

	var _X = _m.mlPX;
	var _Y = _m.mlPY;
	var _W = 400;
	var _HH = 30;
	var _SBY = _Y + 34;
	var _SBH = 26;
	var _RY = _SBY + _SBH + 4;
	var _RH = 28;
	var _ROWS = 10;
	var _FY = _RY + _ROWS * _RH + 2;
	var _FH = 22;

	var _mx = device_mouse_x_to_gui(0);
	var _my = device_mouse_y_to_gui(0);
	var _gw = display_get_gui_width();
	var _gh = display_get_gui_height();
	var _clip = _m.mlOpen ? gpu_get_scissor() : undefined;
	var _guiArea = _m.mlOpen ? ModList_GuiArea() : undefined;
	var _caret = (floor(_m.mlFrame / 30) mod 2 == 0) ? "|" : "";
	var _colBg = make_color_rgb(20, 18, 30);
	var _colHi = make_color_rgb(44, 40, 66);
	var _colBar = make_color_rgb(34, 30, 52);
	// solid 2px edge drawn over the fill, the old outline left a see-through gap when the gui is scaled
	var _frame = function(_x1, _y1, _x2, _y2)
	{
		draw_rectangle(_x1 - 1, _y1 - 1, _x2 + 1, _y1 + 1, false);
		draw_rectangle(_x1 - 1, _y2 - 1, _x2 + 1, _y2 + 1, false);
		draw_rectangle(_x1 - 1, _y1 - 1, _x1 + 1, _y2 + 1, false);
		draw_rectangle(_x2 - 1, _y1 - 1, _x2 + 1, _y2 + 1, false);
	};

	var _language = _m.mlLocale;
	var _prevFont = draw_get_font();
	draw_set_font(ModList_Font());
	draw_set_valign(fa_middle);
	draw_set_halign(fa_left);

	var _hov = (_mx >= _X && _mx <= _X + _W && _my >= _Y && _my <= _Y + _HH);
	// solid, so the moving menu background doesn't show through
	draw_set_alpha(1);
	draw_set_color(_hov ? make_color_rgb(60, 52, 90) : _colBar);
	draw_rectangle(_X, _Y, _X + _W, _Y + _HH, false);
	draw_set_alpha(1);
	draw_set_color(c_black);
	_frame(_X, _Y, _X + _W, _Y + _HH);
	var _title = (_m.mlOpen ? "v" : ">") + "  ";
	if (_m.mlOpen && _m.mlUpdatePage) _title += ModList_Text("Updates", _language);
	else _title += ModList_Text("MODS", _language) + " (" + string(array_length(_m.mlNames)) + ")";
	var _version = "v@VERSION@";
	var _titleScale = min(0.6, (184 - string_width(_version)*0.32) / max(1,string_width(_title)));
	draw_set_color(c_yellow);
	draw_text_transformed(_X + 10, _Y + _HH * 0.5, _title, _titleScale, _titleScale, 0);
	draw_set_color(make_color_rgb(170, 160, 200));
	draw_text_transformed(_X + 16 + string_width(_title) * _titleScale, _Y + _HH * 0.5 + 2, _version, 0.32, 0.32, 0);
	ModList_UpdateHeader(_m,_mx-_X,_my-_Y,_colBg,_colHi);
	if (_m.mlOpen && !_m.mlUpdatePage)
	{
		var _sh = (_mx >= _X + _W - 96 && _mx <= _X + _W - 6 && _my >= _Y + 4 && _my <= _Y + _HH - 4);
		draw_set_color(_sh ? _colHi : _colBg);
		draw_rectangle(_X + _W - 96, _Y + 5, _X + _W - 6, _Y + _HH - 5, false);
		draw_set_halign(fa_center);
		draw_set_color(c_white);
		draw_text_transformed(_X + _W - 51, _Y + _HH * 0.5, (_m.mlSort == 1) ? ModList_Text("Sort: Newest", _language) : ModList_Text("Sort: A-Z", _language), 0.34, 0.34, 0);
		draw_set_halign(fa_left);
	}

	var _bottom = _Y + _HH;
	if (_m.mlOpen && _m.mlUpdatePage) {
		ModList_DrawUpdates(_m,_mx-_X,_my-_Y,_colBg,_colHi,_colBar);
		_bottom = _FY + _FH;
	} else if (_m.mlOpen)
	{
		var _nf = array_length(_m.mlFolders);
		var _custom = _m.mlSec >= 1 && _m.mlSec - 1 < _nf;

		draw_set_alpha(1);
		draw_set_color(_colBar);
		draw_rectangle(_X, _SBY, _X + _W, _SBY + _SBH, false);
		draw_set_alpha(1);
		draw_set_color(c_black);
		_frame(_X, _SBY, _X + _W, _SBY + _SBH);

		var _secName = ModList_Text("All Mods", _language);
		if (_custom)
		{
			_secName = _m.mlFolders[_m.mlSec - 1].name;
		}
		var _secText = _secName + "  (" + string(array_length(_m.mlView)) + ")";
		if (_m.mlEdit == "folder")
		{
			_secText = _m.mlEditText + _caret;
		}
		else if (_custom && _m.mlFolderEdit)
		{
			_secText = _secName + ModList_Text("  - pick mods", _language);
		}

		var _sbMid = _SBY + _SBH * 0.5;
		draw_set_halign(fa_center);
		draw_set_color((_mx <= _X + 24 && _my >= _SBY && _my <= _SBY + _SBH) ? c_yellow : c_white);
		draw_text_transformed(_X + 12, _sbMid, "<", 0.5, 0.5, 0);
		draw_set_color((_mx >= _X + _W - 198 && _mx <= _X + _W - 176 && _my >= _SBY && _my <= _SBY + _SBH) ? c_yellow : c_white);
		draw_text_transformed(_X + _W - 187, _sbMid, ">", 0.5, 0.5, 0);

		if (_m.mlEdit == "folder")
		{
			draw_set_color(c_black);
			draw_rectangle(_X + 28, _SBY + 3, _X + _W - 202, _SBY + _SBH - 3, false);
			draw_set_color(c_white);
			draw_rectangle(_X + 28, _SBY + 3, _X + _W - 202, _SBY + _SBH - 3, true);
		}
		ModList_GuiClip(_clip, _guiArea, _X + 26, _SBY, _W - 226, _SBH);
		draw_set_color(_m.mlSec >= 1 ? make_color_rgb(255, 220, 140) : c_white);
		draw_text_transformed(_X + 26 + (_W - 226) * 0.5, _sbMid, _secText, 0.45, 0.45, 0);
		gpu_set_scissor(_clip);

		var _btn = [ModList_Text("New", _language), "", "", ""];
		var _bx = [_X + _W - 124, _X + _W - 80, _X + _W - 36, _X + _W - 172];
		var _bw = [40, 40, 36, 44];
		var _bc = [c_white, c_white, make_color_rgb(240, 120, 120), c_white];
		if (_m.mlSec == 0)
		{
			_btn[1] = ModList_Text("All On", _language);
			_btn[2] = ModList_Text("All Off", _language);
			_bw[1] = 42;
			_bx[1] = _X + _W - 82;
			_bw[2] = 38;
			_bx[2] = _X + _W - 38;
			_bc[1] = make_color_rgb(120, 230, 120);
		}
		else if (_custom)
		{
			_btn[1] = _m.mlFolderEdit ? ModList_Text("Done", _language) : ModList_Text("Edit", _language);
			_btn[2] = (_m.mlDelArm > 0) ? ModList_Text("Sure?", _language) : ModList_Text("Del", _language);
			if (!_m.mlFolderEdit)
			{
				var _fon = ModList_AnyEnabled(_m, _m.mlFolders[_m.mlSec - 1].mods);
				_btn[3] = _fon ? ModList_Text("All Off", _language) : ModList_Text("All On", _language);
				_bc[3] = _fon ? make_color_rgb(240, 120, 120) : make_color_rgb(120, 230, 120);
			}
		}
		for (var _b = 0; _b < 4; _b++)
		{
			if (_btn[_b] != "")
			{
				var _bh = (_mx >= _bx[_b] && _mx <= _bx[_b] + _bw[_b] && _my >= _SBY && _my <= _SBY + _SBH);
				draw_set_color(_bh ? _colHi : _colBg);
				draw_rectangle(_bx[_b] + 1, _SBY + 3, _bx[_b] + _bw[_b] - 2, _SBY + _SBH - 3, false);
				draw_set_color(_bc[_b]);
				draw_text_transformed(_bx[_b] + _bw[_b] * 0.5, _sbMid, _btn[_b], (string_length(_btn[_b]) > 5) ? 0.3 : 0.36, (string_length(_btn[_b]) > 5) ? 0.3 : 0.36, 0);
			}
		}
		draw_set_halign(fa_left);

		var _view = _m.mlView, _linkHover = -1;
		var _onText = ModList_Text("ON", _language), _offText = ModList_Text("OFF", _language);
		for (var _r = 0; _r < _ROWS; _r++)
		{
			var _ry = _RY + _r * _RH;
			var _vp = _r + _m.mlScroll;
			var _rhov = (_mx >= _X && _mx <= _X + _W && _my >= _ry && _my <= _ry + _RH - 2);
			var _hasRow = _vp < array_length(_view);
			var _mi = _hasRow ? _view[_vp] : -1;

			draw_set_alpha(0.85);
			if (_hasRow && _m.mlFlash == _m.mlNames[_mi] && _m.mlFlashT > 0)
			{
				draw_set_color(make_color_rgb(90, 90, 40));
			}
			else
			{
				draw_set_color((_hasRow && _rhov) ? _colHi : _colBg);
			}
			draw_rectangle(_X, _ry, _X + _W, _ry + _RH - 2, false);
			draw_set_alpha(1);

			if (_hasRow)
			{
				var _on = _m.mlOn[_mi];
				var _base = _m.mlNames[_mi];
				var _mid = _ry + _RH * 0.5 - 1;

				var _armed = (_m.mlDelMod == _base && _m.mlDelModT > 0);
				if (_armed)
				{
					draw_set_alpha(0.85);
					draw_set_color(make_color_rgb(90, 30, 30));
					draw_rectangle(_X, _ry, _X + _W, _ry + _RH - 2, false);
					draw_set_alpha(1);
				}
				draw_set_color(_on ? make_color_rgb(40, 170, 70) : make_color_rgb(150, 45, 45));
				draw_rectangle(_X + 8, _ry + 5, _X + 48, _ry + _RH - 7, false);
				draw_set_halign(fa_center);
				draw_set_color(c_white);
				draw_text_transformed(_X + 28, _mid, _on ? _onText : _offText, 0.38, 0.38, 0);
				draw_set_halign(fa_left);

				var _label = (_mi < array_length(_m.mlLabels)) ? _m.mlLabels[_mi] : ModList_DisplayName(_base);
				if (_m.mlEdit == "alias" && _m.mlEditKey == _base)
				{
					draw_set_color(c_black);
					draw_rectangle(_X + 54, _ry + 3, _X + _W - 74, _ry + _RH - 5, false);
					draw_set_color(c_white);
					draw_rectangle(_X + 54, _ry + 3, _X + _W - 74, _ry + _RH - 5, true);
					_label = ModList_DisplayName(_m.mlEditText) + _caret;
				}
				if (_armed)
				{
					_label = ModList_Text("Click X again to remove from list", _language);
				}
				// Ordinary names are already measured and truncated by ModList_Label.
				var _clipName = _armed || _m.mlEdit == "alias" || _mi >= array_length(_m.mlLabels) || string_pos(chr(10),_label)>0;
				if (_clipName) ModList_GuiClip(_clip, _guiArea, _X + 56, _ry, _W - 132, _RH);
				draw_set_color(_armed ? make_color_rgb(255, 150, 150) : (_on ? c_white : c_gray));
				draw_text_transformed(_X + 58, _mid, _label, 0.45, 0.45, 0);
				if (!_armed && _mi < array_length(_m.mlLinkLabels) && _m.mlLinkLabels[_mi] != ""
					&& !(_m.mlEdit == "alias" && _m.mlEditKey == _base)) {
					if (_rhov) _linkHover = _mi;
					draw_set_halign(fa_right);
					draw_set_color(_m.mlLinkWarnings[_mi] ? make_color_rgb(255,185,86) : (_on ? make_color_rgb(145,208,242) : c_gray));
					draw_text_transformed(_X + 320, _mid, _m.mlLinkLabels[_mi], 0.37, 0.37, 0);
					draw_set_halign(fa_left);
				}
				if (_clipName) gpu_set_scissor(_clip);

				if (_custom && !_m.mlFolderEdit)
				{
					var _xh = (_mx >= _X + _W - 70 && _mx < _X + _W - 38 && _my >= _ry && _my <= _ry + _RH - 2);
					draw_set_color((_xh || _armed) ? make_color_rgb(150, 45, 45) : _colBar);
					draw_rectangle(_X + _W - 68, _ry + 4, _X + _W - 42, _ry + _RH - 6, false);
					draw_set_halign(fa_center);
					draw_set_color(make_color_rgb(240, 120, 120));
					draw_text_transformed(_X + _W - 55, _mid, "X", 0.4, 0.4, 0);
					draw_set_halign(fa_left);
				}
				var _icon = "";
				var _iconCol = c_white;
				if (_m.mlSec == 0)
				{
					_icon = "+";
					_iconCol = make_color_rgb(140, 220, 255);
				}
				else if (_custom && _m.mlFolderEdit)
				{
					var _inF = ModList_Contains(_m.mlFolders[_m.mlSec - 1].mods, _base);
					_icon = _inF ? "-" : "+";
					_iconCol = _inF ? make_color_rgb(240, 120, 120) : make_color_rgb(120, 230, 120);
				}
				if (_icon != "")
				{
					var _ih = (_mx >= _X + _W - 36 && _mx <= _X + _W - 6 && _my >= _ry && _my <= _ry + _RH - 2);
					draw_set_color(_ih ? _colHi : _colBar);
					draw_rectangle(_X + _W - 34, _ry + 4, _X + _W - 8, _ry + _RH - 6, false);
					draw_set_halign(fa_center);
					draw_set_color(_iconCol);
					draw_text_transformed(_X + _W - 21, _mid, _icon, 0.5, 0.5, 0);
					draw_set_halign(fa_left);
				}
			}
		}

		var _total = array_length(_view);
		if (_total > _ROWS)
		{
			var _trackH = _ROWS * _RH - 2;
			var _thumbH = max(16, _trackH * _ROWS / _total);
			var _thumbY = _RY + (_trackH - _thumbH) * (_m.mlScroll / (_total - _ROWS));
			draw_set_color(c_black);
			draw_rectangle(_X + _W - 6, _RY, _X + _W - 1, _RY + _trackH, false);
			var _sbHot = _m.mlSbDrag || (_mx >= _X + _W - 8 && _mx <= _X + _W + 6 && _my >= _RY && _my <= _RY + _trackH);
			draw_set_color(_sbHot ? make_color_rgb(200, 190, 240) : make_color_rgb(150, 140, 190));
			draw_rectangle(_X + _W - 6, _thumbY, _X + _W - 1, _thumbY + _thumbH, false);
		}
		else if (_total == 0)
		{
			draw_set_halign(fa_center);
			draw_set_color(c_gray);
			var _empty = ModList_Text("No mods here", _language);
			if (_custom)
			{
				_empty = ModList_Text("Empty folder - press Edit to add mods", _language);
			}
			draw_text_transformed(_X + _W * 0.5, _RY + _RH * 0.5 - 1, _empty, 0.4, 0.4, 0);
			draw_set_halign(fa_left);
		}

		draw_set_alpha(1);
		draw_set_color(_colBar);
		draw_rectangle(_X, _FY, _X + _W, _FY + _FH, false);
		draw_set_color(c_black);
		_frame(_X, _FY, _X + _W, _FY + _FH);
		draw_set_halign(fa_center);
		draw_set_color(make_color_rgb(150, 145, 175));
		var _footer = ModList_LinkFooter(_m, _linkHover);
		draw_text_transformed(_X + _W * 0.5, _FY + _FH * 0.5, _footer, 0.34, 0.34, 0);
		draw_set_halign(fa_left);
		_bottom = _FY + _FH;

		if (_m.mlPop >= 0 && _m.mlPop < array_length(_m.mlNames))
		{
			var _px = (_X + _W + 182 > _gw) ? _X - 176 : _X + _W + 6;
			var _pw = 170;
			var _ph = 22;
			var _pmod = _m.mlNames[_m.mlPop];
			if (_nf == 0)
			{
				draw_set_color(c_black);
				draw_rectangle(_px - 1, _m.mlPopY - 1, _px + _pw + 1, _m.mlPopY + _ph + 1, false);
				draw_set_color(_colBg);
				draw_rectangle(_px, _m.mlPopY, _px + _pw, _m.mlPopY + _ph, false);
				draw_set_color(c_gray);
				draw_text_transformed(_px + 8, _m.mlPopY + _ph * 0.5, ModList_Text("No folders yet - press New", _language), 0.34, 0.34, 0);
			}
			else
			{
				draw_set_color(c_black);
				draw_rectangle(_px - 1, _m.mlPopY - 1, _px + _pw + 1, _m.mlPopY + _nf * _ph + 1, false);
				for (var _p = 0; _p < _nf; _p++)
				{
					var _py = _m.mlPopY + _p * _ph;
					var _phov = (_mx >= _px && _mx <= _px + _pw && _my >= _py && _my < _py + _ph);
					draw_set_color(_phov ? _colHi : _colBg);
					draw_rectangle(_px, _py, _px + _pw, _py + _ph - 1, false);
					var _inP = ModList_Contains(_m.mlFolders[_p].mods, _pmod);
					draw_set_color(_inP ? make_color_rgb(120, 230, 120) : c_gray);
					draw_text_transformed(_px + 8, _py + _ph * 0.5, _inP ? "[x]" : "[ ]", 0.38, 0.38, 0);
					ModList_GuiClip(_clip, _guiArea, _px + 30, _py, _pw - 34, _ph);
					draw_set_color(c_white);
					draw_text_transformed(_px + 32, _py + _ph * 0.5, _m.mlFolders[_p].name, 0.38, 0.38, 0);
					gpu_set_scissor(_clip);
				}
			}
		}
	}

	if (_m.mlMsgT > 0)
	{
		_m.mlMsgT -= 1;
		if (!_m.mlOpen || !_m.mlUpdatePage) {
			ModList_Notice(_X, _bottom, ModList_Message(_m.mlMsg), _m.mlFrame);
			_bottom += 24;
		}
	}
	if (_m.mlErr != "")
	{
		draw_set_color(c_red);
		draw_text_transformed(_X, _bottom + 14, ModList_Message(_m.mlErr), 0.4, 0.4, 0);
		_bottom += 24;
	}
	if (_m.mlNote != "")
	{
		draw_set_color(c_orange);
		draw_text_transformed(_X, _bottom + 14, ModList_Message(_m.mlNote), 0.4, 0.4, 0);
		_bottom += 24;
	}
	if (_m.mlDebugT > 0)
	{
		_m.mlDebugT -= 1;
		ModList_Notice(_X, _bottom, ModList_Text("Copied debug to clipboard", _language), _m.mlFrame);
	}

	// scroll bar for the game's mod warning window. the window is centred and scaled
	// from a 640x360 layout, so the list sits at the same spot every time
	if (is_array(_m.mlPopBar))
	{
		var _sb = min(_gw / 640, _gh / 360);
		var _pbx = _gw * 0.5 + 111 * _sb;
		var _pby0 = _gh * 0.5 - 38.7 * _sb;
		var _pby1 = _gh * 0.5 + 52.7 * _sb;
		var _bww = 3 * _sb;
		var _bn2 = _m.mlPopBar[1];
		var _bv = _m.mlPopBar[2];
		var _bth = max(6 * _sb, (_pby1 - _pby0) * _bv / _bn2);
		var _bty = _pby0 + (_pby1 - _pby0 - _bth) * (_m.mlPopBar[0] / max(1, _bn2 - _bv));
		draw_set_alpha(1);
		draw_set_color(make_color_rgb(24, 18, 44));
		draw_rectangle(_pbx, _pby0, _pbx + _bww, _pby1, false);
		draw_set_color(make_color_rgb(150, 140, 190));
		draw_rectangle(_pbx, _bty, _pbx + _bww, _bty + _bth, false);
	}

	draw_set_alpha(1);
	draw_set_color(c_white);
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);
	draw_set_font(_prevFont);
});
OnModDrawGUIEnd(variable_global_get("__ML_DRAW__"));
