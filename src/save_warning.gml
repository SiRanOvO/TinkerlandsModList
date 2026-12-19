	// the game's "save file mods don't match" window can list so many mods that its
	// buttons end up off screen. keep the window the same size and scroll the list instead
	_m.mlPopBar = undefined;
	var _mm = instance_find(objMenuMain, 0);
	var _mcPop = variable_instance_exists(_mm, "menuController") ? _mm.menuController : undefined;
	var _pp = (is_struct(_mcPop) && variable_struct_exists(_mcPop, "popup")) ? _mcPop.popup : undefined;
	if (is_struct(_pp) && variable_struct_exists(_pp, "str") && is_string(_pp.str))
	{
		if (!variable_struct_exists(_pp, "mlBody"))
		{
			var _pl = string_split(_pp.str, "\n");
			_pp.mlBody = [];
			_pp.mlHead = "";
			_pp.mlTag = "";
			_pp.mlTop = 0;
			_pp.mlShown = -1;
			if (array_length(_pl) > 12)
			{
				_pp.mlHead = _pl[0] + "\n" + _pl[1] + "\n";
				for (var _pq = 2; _pq < array_length(_pl); _pq++)
				{
					array_push(_pp.mlBody, _pl[_pq]);
				}
				// the first entry carries the text size tag, keep it for every scroll position
				var _b0 = _pp.mlBody[0];
				if (string_copy(_b0, 1, 7) == "[scale,")
				{
					var _tagEnd = string_pos("]", _b0);
					_pp.mlTag = string_copy(_b0, 1, _tagEnd);
					_pp.mlBody[0] = string_delete(_b0, 1, _tagEnd);
				}
				// long names wrap onto a second line and make the window jump in size,
				// so cut every mod name to 25 characters
				for (var _pt2 = 0; _pt2 < array_length(_pp.mlBody); _pt2++)
				{
					var _ln2 = _pp.mlBody[_pt2];
					var _tags = "";
					while (string_char_at(_ln2, 1) == "[" && string_char_at(_ln2, 2) != "[" && string_pos("]", _ln2) > 0)
					{
						var _te = string_pos("]", _ln2);
						_tags += string_copy(_ln2, 1, _te);
						_ln2 = string_delete(_ln2, 1, _te);
					}
					var _lead = "";
					if (string_char_at(_ln2, 1) == "(" && string_pos(") ", _ln2) > 0)
					{
						var _pe = string_pos(") ", _ln2) + 1;
						_lead = string_copy(_ln2, 1, _pe);
						_ln2 = string_delete(_ln2, 1, _pe);
					}
					_ln2 = ModList_DisplayName(_ln2);
					if (string_length(_ln2) > 25) _ln2 = string_copy(_ln2, 1, 25) + "...";
					_pp.mlBody[_pt2] = (string_trim(_lead + _ln2) == "") ? "" : _tags + _lead + _ln2;
				}
				// the game's text ends with a line break, drop the empty line it leaves
				var _keepB = [];
				for (var _pk = 0; _pk < array_length(_pp.mlBody); _pk++)
				{
					if (_pp.mlBody[_pk] != "") array_push(_keepB, _pp.mlBody[_pk]);
				}
				_pp.mlBody = _keepB;
			}
		}
		var _bn = array_length(_pp.mlBody);
		// once a button below the list is clicked the game starts loading but keeps the
		// window around for a moment, so stop showing the bar from then on
		var _pgone = (variable_struct_exists(_pp, "wait") && _pp.wait == true) || (variable_struct_exists(_mcPop, "wait") && _mcPop.wait == true);
		// only the "Play anyway" / "Accept" labels count, the game ignores clicks on the rest of the button
		var _pbs = min(display_get_gui_width() / 640, display_get_gui_height() / 360);
		var _pbx = (device_mouse_x_to_gui(0) - display_get_gui_width() * 0.5) / _pbs;
		var _pby = (device_mouse_y_to_gui(0) - display_get_gui_height() * 0.5) / _pbs;
		if (mouse_check_button_pressed(mb_left) && _pby >= 63 && _pby <= 75 && ((_pbx >= -2.5 && _pbx <= 61.5) || (_pbx >= 78 && _pbx <= 112.5))) _pp.mlDone = true;
		if (variable_struct_exists(_pp, "mlDone")) _pgone = true;
		if (_bn > 8 && !_pgone)
		{
			var _vis = 8;
			if (mouse_wheel_up()) _pp.mlTop -= 1;
			if (mouse_wheel_down()) _pp.mlTop += 1;
			// drag the scroll bar (same spot the draw event puts it)
			var _psb = min(display_get_gui_width() / 640, display_get_gui_height() / 360);
			var _ptx = display_get_gui_width() * 0.5 + 111 * _psb;
			var _pt0 = display_get_gui_height() * 0.5 - 38.7 * _psb;
			var _pt1 = display_get_gui_height() * 0.5 + 52.7 * _psb;
			var _pth = max(6 * _psb, (_pt1 - _pt0) * _vis / _bn);
			var _ptop = _pt0 + (_pt1 - _pt0 - _pth) * (clamp(_pp.mlTop, 0, _bn - _vis) / max(1, _bn - _vis));
			var _pmx = device_mouse_x_to_gui(0);
			var _pmy = device_mouse_y_to_gui(0);
			if (mouse_check_button_pressed(mb_left) && _pmx >= _ptx - 6 * _psb && _pmx <= _ptx + 9 * _psb && _pmy >= _pt0 && _pmy <= _pt1)
			{
				_m.mlPopDrag = true;
				_m.mlPopOff = (_pmy >= _ptop && _pmy <= _ptop + _pth) ? (_pmy - _ptop) : _pth * 0.5;
			}
			if (_m.mlPopDrag)
			{
				if (!mouse_check_button(mb_left))
				{
					_m.mlPopDrag = false;
				}
				else
				{
					_pp.mlTop = round((_pmy - _m.mlPopOff - _pt0) / max(1, _pt1 - _pt0 - _pth) * (_bn - _vis));
				}
			}
			_pp.mlTop = clamp(_pp.mlTop, 0, _bn - _vis);
			_m.mlPopBar = [_pp.mlTop, _bn, _vis];
			if (_pp.mlShown != _pp.mlTop)
			{
				_pp.mlShown = _pp.mlTop;
				var _ns = _pp.mlHead + _pp.mlTag;
				for (var _pv = _pp.mlTop; _pv < _pp.mlTop + _vis; _pv++)
				{
					_ns += _pp.mlBody[_pv] + ((_pv < _pp.mlTop + _vis - 1) ? "\n" : "");
				}
				_pp.str = _ns;
			}
		}
	}
