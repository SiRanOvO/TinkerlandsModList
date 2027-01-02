function ModList_Index(_list, _value) {
    return array_get_index(_list, _value);
}

function ModList_Notice(_x, _bottom, _text, _frame) {
    draw_set_color(c_black);
    for (var _i = 0; _i < 8; _i++) {
        draw_text_transformed(_x + lengthdir_x(1.5, _i * 45), _bottom + 14 + lengthdir_y(1.5, _i * 45), _text, 0.45, 0.45, 0);
    }
    draw_set_color(make_color_hsv(floor(_frame * 1.42) mod 256, 170, 255));
    draw_text_transformed(_x, _bottom + 14, _text, 0.45, 0.45, 0);
}

function ModList_Contains(_list, _value) {
    return ModList_Index(_list, _value) >= 0;
}

function ModList_Equal(_a, _b) {
    if (array_length(_a) != array_length(_b)) return false;
    for (var _i = 0; _i < array_length(_a); _i++) {
        if (_a[_i] != _b[_i]) return false;
    }
    return true;
}

function ModList_Join(_separator, _list) {
    var _text = "";
    for (var _i = 0; _i < array_length(_list); _i++) {
        if (_i > 0) _text += _separator;
        _text += _list[_i];
    }
    return _text;
}

function ModList_SaveFolders(_folders) {
    ini_open("modlist.ini");
    ini_section_delete("folders");
    ini_write_real("folders", "count", array_length(_folders));
    for (var _i = 0; _i < array_length(_folders); _i++) {
        ini_write_string("folders", "name" + string(_i), _folders[_i].name);
        ini_write_string("folders", "mods" + string(_i), ModList_Join("|", _folders[_i].mods));
    }
    ini_close();
}

function ModList_ToggleMembership(_folder, _name) {
    var _index = ModList_Index(_folder.mods, _name);
    if (_index < 0) array_push(_folder.mods, _name);
    else {
        for (var _i = array_length(_folder.mods) - 1; _i >= _index; _i--) {
            if (_folder.mods[_i] == _name) array_delete(_folder.mods, _i, 1);
        }
    }
}

function ModList_AnyEnabled(_m, _members) {
    for (var _i = 0; _i < array_length(_m.mlNames); _i++) {
        if (_m.mlOn[_i] && ModList_Contains(_members, _m.mlNames[_i])) return true;
    }
    return false;
}

function ModList_SetEnabled(_m, _names, _enabled) {
    if (!_m.mlScanDone) return;
    _names = ModList_LinkSelection(_m, _names, _enabled);
    if (is_undefined(_names)) return;
    _m.mlConfirmUntil = 0;
    ini_open("modlist.ini");
    for (var _i = 0; _i < array_length(_m.mlNames); _i++) {
        if (!ModList_Contains(_names, _m.mlNames[_i])) continue;
        _m.mlOn[_i] = _enabled;
        ini_write_string("want", _m.mlNames[_i], _enabled ? "on" : "off");
    }
    ini_close();
    _m.mlTick = 9999;
    _m.mlForce = true;
    _m.mlClicked = true;
}

function ModList_View(_m, _custom) {
    var _members = (_custom && !_m.mlFolderEdit) ? _m.mlFolders[_m.mlSec - 1].mods : undefined;
    var _rank = {};
    if (is_array(_members)) {
        for (var _i = 0; _i < array_length(_members); _i++) variable_struct_set(_rank, _members[_i], _i);
    }
    var _keys = [];
    var _groups = {};
    for (var _i = 0; _i < array_length(_m.mlNames); _i++) {
        var _name = _m.mlNames[_i];
        if (is_array(_members) && !variable_struct_exists(_rank, _name)) continue;
        var _key = _m.mlSort == 0 ? _m.mlSortKey[_i] : (is_array(_members) ? variable_struct_get(_rank, _name) : _m.mlAdded[_i]);
        var _group = variable_struct_get(_groups, "k:" + string(_key));
        if (!is_array(_group)) {
            _group = [];
            variable_struct_set(_groups, "k:" + string(_key), _group);
            array_push(_keys, _key);
        }
        array_push(_group, _i);
    }
    // Sort distinct ranks in the engine; equal ranks keep their directory order.
    array_sort(_keys, _m.mlSort == 0);
    var _view = [];
    for (var _i = 0; _i < array_length(_keys); _i++) {
        var _group = variable_struct_get(_groups, "k:" + string(_keys[_i]));
        array_copy(_view, array_length(_view), _group, 0, array_length(_group));
    }
    return _view;
}

function ModList_Label(_text, _suffix, _width = 262) {
    var _maxWidth = _width / 0.45;
    if (string_width(_text + _suffix) <= _maxWidth) return _text + _suffix;
    var _lo = 1;
    var _hi = string_length(_text);
    while (_lo < _hi) {
        var _mid = ceil((_lo + _hi) / 2);
        if (string_width(string_copy(_text, 1, _mid) + "..." + _suffix) <= _maxWidth) _lo = _mid;
        else _hi = _mid - 1;
    }
    return string_copy(_text, 1, _lo) + "..." + _suffix;
}

function ModList_DoubleClick(_m, _target) {
    if (_m.mlLastTarget == _target && _m.mlFrame - _m.mlLastClick < 24) {
        _m.mlLastTarget = "";
        return true;
    }
    _m.mlLastTarget = _target;
    _m.mlLastClick = _m.mlFrame;
    return false;
}

function ModList_EditFolder(_m, _index) {
    _m.mlEdit = "folder";
    _m.mlEditKey = string(_index);
    _m.mlEditText = _m.mlFolders[_index].name;
}

// Return true if accepting the text consumed this click.
function ModList_EditInput(_m, _x, _y, _click) {
    var _t = _m.mlEditText;
    var _shift = keyboard_check(vk_shift);
    for (var _k = 65; _k <= 90; _k++) {
        if (keyboard_check_pressed(_k)) _t += chr(_shift ? _k : _k + 32);
    }
    for (var _k = 48; !_shift && _k <= 57; _k++) {
        if (keyboard_check_pressed(_k)) _t += chr(_k);
    }
    for (var _k = 96; _k <= 105; _k++) {
        if (keyboard_check_pressed(_k)) _t += chr(_k - 48);
    }
    if (keyboard_check_pressed(vk_space)) _t += " ";
    if (keyboard_check_pressed(189)) _t += _shift ? "_" : "-";
    if (keyboard_check_pressed(190)) _t += ".";
    if (keyboard_check(vk_backspace)) {
        if (keyboard_check_pressed(vk_backspace) || _m.mlBackT > 24) {
            _t = string_copy(_t, 1, string_length(_t) - 1);
            if (_m.mlBackT > 24) _m.mlBackT = 21;
        }
        _m.mlBackT++;
    } else _m.mlBackT = 0;
    if (keyboard_check(vk_control) && keyboard_check_pressed(vk_delete)) _t = "";
    _m.mlEditText = string_copy(_t, 1, 32);
    if (!keyboard_check_pressed(vk_enter)) {
        if (keyboard_check_pressed(vk_escape)) {
            _m.mlEdit = "";
            return false;
        }
        var _inField = _m.mlEdit == "folder" && _x >= 26 && _x <= 200 && _y >= 34 && _y <= 60;
        if (!_click || _inField) return false;
    }
    var _text = string_trim(_m.mlEditText);
    if (_m.mlEdit == "alias") {
        ini_open("modlist.ini");
        if (_text == "" || _text == _m.mlEditKey) ini_key_delete("alias", _m.mlEditKey);
        else ini_write_string("alias", _m.mlEditKey, _text);
        ini_close();
    } else if (_text != "") {
        _m.mlFolders[real(_m.mlEditKey)].name = _text;
        ModList_SaveFolders(_m.mlFolders);
    }
    _m.mlEdit = "";
    _m.mlTick = 9999;
    return true;
}

function ModList_SectionClick(_m, _x) {
    var _section = _m.mlSec;
    var _count = array_length(_m.mlFolders) + 1;
    var _custom = _section > 0;
    if (_x <= 24) _section = (_section + _count - 1) mod _count;
    else if (_x >= 202 && _x <= 224) _section = (_section + 1) mod _count;
    else if (_custom && !_m.mlFolderEdit && _x >= 228 && _x <= 272) {
        var _members = _m.mlFolders[_section - 1].mods;
        ModList_SetEnabled(_m, _members, !ModList_AnyEnabled(_m, _members));
    } else if (_x >= 276 && _x <= 316) {
        array_push(_m.mlFolders, {name: "New Folder", mods: []});
        ModList_SaveFolders(_m.mlFolders);
        _section = array_length(_m.mlFolders);
        _m.mlSec = _section;
        _m.mlFolderEdit = true;
        ModList_EditFolder(_m, _section - 1);
    } else if (!_custom && _x >= 318) ModList_SetEnabled(_m, _m.mlNames, _x < 362);
    else if (_custom && _x >= 320 && _x <= 360) {
        _m.mlFolderEdit = !_m.mlFolderEdit;
        _m.mlScroll = 0;
    } else if (_custom && _x >= 364) {
        if (_m.mlDelArm > 0) {
            array_delete(_m.mlFolders, _section - 1, 1);
            ModList_SaveFolders(_m.mlFolders);
            _section = 0;
        } else _m.mlDelArm = 120;
    } else if (_custom && _x > 26 && _x < 200 && ModList_DoubleClick(_m, "sec" + string(_section))) {
        ModList_EditFolder(_m, _section - 1);
    }
    if (_section != _m.mlSec) {
        _m.mlConfirmUntil = 0;
        _m.mlSec = _section;
        _m.mlScroll = 0;
        _m.mlFolderEdit = false;
        _m.mlDelArm = 0;
    }
    ini_open("modlist.ini");
    ini_write_real("ui", "section", _section);
    ini_close();
}

function ModList_RowClick(_m, _row, _x) {
    var _pos = _row + _m.mlScroll;
    if (_pos >= array_length(_m.mlView)) return;
    var _idx = _m.mlView[_pos];
    var _name = _m.mlNames[_idx];
    if (_x >= 6 && _x <= 50) {
        ModList_SetEnabled(_m, [_name], !_m.mlOn[_idx]);
        _m.mlFlash = _name;
        _m.mlFlashT = 20;
        return;
    }
    var _custom = _m.mlSec > 0;
    if (_custom && !_m.mlFolderEdit && _x >= 330 && _x < 362) {
        if (_m.mlDelMod != _name) {
            _m.mlDelMod = _name;
            _m.mlDelModT = 180;
        } else {
            var _folder = _m.mlFolders[_m.mlSec - 1];
            ModList_ToggleMembership(_folder, _name);
            ModList_SaveFolders(_m.mlFolders);
            _m.mlMsg = "Removed from " + _folder.name;
            _m.mlMsgT = 150;
            _m.mlDelMod = "";
            _m.mlDelModT = 0;
        }
    } else if (_x >= 364) {
        if (!_custom) {
            _m.mlPop = _idx;
            _m.mlPopY = _m.mlPY + 64 + _row * 28;
        } else if (_m.mlFolderEdit) {
            ModList_ToggleMembership(_m.mlFolders[_m.mlSec - 1], _name);
            ModList_SaveFolders(_m.mlFolders);
        }
    } else if (ModList_DoubleClick(_m, "mod" + _name)) {
        _m.mlEdit = "alias";
        _m.mlEditKey = _name;
        ini_open("modlist.ini");
        _m.mlEditText = ini_read_string("alias", _name, _name);
        ini_close();
    }
}

function ModList_Input(_m, _mx, _my, _click, _held, _wheelUp, _wheelDown) {
    var _x = _mx - _m.mlPX;
    var _y = _my - _m.mlPY;
    if (_click) _m.mlViewDirty = true;
    if (_m.mlEdit != "" && ModList_EditInput(_m, _x, _y, _click)) _click = false;
    if (_m.mlOpen && !_m.mlHdrDown && !_m.mlSbDrag) {
        if (_click && _x >= 204 && _x <= 298 && _y >= 4 && _y <= 26) {
            _m.mlUpdatePage = !_m.mlUpdatePage;
            // Remember the first visit even if the local scan is still running.
            if (_m.mlUpdatePage && _m.mlUpdates.task == "deferred") _m.mlUpdates.task = "init";
            _m.mlPop = -1;
            return;
        }
        if (_m.mlUpdatePage && (_y >= 30 || _x >= 304)) {
            if (_click) ModList_UpdateInput(_m.mlUpdates,_x,_y);
            return;
        }
    }
    var _total = array_length(_m.mlView);
    var _maxScroll = max(0, _total - 10);
    if (_m.mlOpen && _x >= 0 && _x <= 400 && _y >= 64 && _y <= 344) {
        if (_wheelUp) _m.mlScroll = max(0, _m.mlScroll - 1);
        if (_wheelDown) _m.mlScroll = min(_maxScroll, _m.mlScroll + 1);
    }
    if (_click && _m.mlEdit == "" && _x >= 0 && _x <= 400 && _y >= 0 && _y <= 30) {
        if (_m.mlOpen && _x >= 304 && _x <= 394 && _y >= 4 && _y <= 26) {
            _m.mlSort = 1 - _m.mlSort;
            _m.mlScroll = 0;
            ini_open("modlist.ini");
            ini_write_real("ui", "sort", _m.mlSort);
            ini_close();
            return;
        }
        _m.mlHdrDown = true;
        _m.mlHdrMoved = false;
        _m.mlDownX = _mx;
        _m.mlDownY = _my;
        _m.mlPop = -1;
        _click = false;
    }
    if (_m.mlHdrDown) {
        var _dx = _mx - _m.mlDownX;
        var _dy = _my - _m.mlDownY;
        if (abs(_dx) + abs(_dy) > 4) _m.mlHdrMoved = true;
        if (_m.mlHdrMoved) {
            _m.mlPX = clamp(_m.mlPX + _dx, 0, max(0, display_get_gui_width() - 400));
            _m.mlPY = clamp(_m.mlPY + _dy, 0, max(0, display_get_gui_height() - 30));
            _m.mlDownX = _mx;
            _m.mlDownY = _my;
        }
        if (!_held) {
            _m.mlHdrDown = false;
            ini_open("modlist.ini");
            if (_m.mlHdrMoved) {
                ini_write_real("ui", "x", _m.mlPX);
                ini_write_real("ui", "y", _m.mlPY);
            } else {
                _m.mlOpen = !_m.mlOpen;
                _m.mlConfirmUntil = 0;
                ini_write_real("ui", "open", _m.mlOpen ? 1 : 0);
            }
            ini_close();
        }
    }
    if (_m.mlOpen && _maxScroll > 0 && (_m.mlSbDrag || (_click && _x >= 392 && _x <= 406 && _y >= 64 && _y <= 342))) {
        var _thumb = max(16, 2780 / _total);
        var _offset = _y - 64;
        if (_click) {
            var _top = (278 - _thumb) * _m.mlScroll / _maxScroll;
            _m.mlSbOff = (_offset >= _top && _offset <= _top + _thumb) ? _offset - _top : _thumb * 0.5;
            _m.mlSbDrag = true;
            _click = false;
        }
        if (_held) _m.mlScroll = clamp(round((_offset - _m.mlSbOff) / max(1, 278 - _thumb) * _maxScroll), 0, _maxScroll);
    }
    if (!_held || !_m.mlOpen || _maxScroll == 0) _m.mlSbDrag = false;
    if (!_click) return;
    if (_m.mlPop >= 0) {
        var _px = _m.mlPX + 582 > display_get_gui_width() ? -176 : 406;
        var _index = floor((_my - _m.mlPopY) / 22);
        if (_x >= _px && _x <= _px + 170 && _index >= 0 && _index < array_length(_m.mlFolders)) {
            ModList_ToggleMembership(_m.mlFolders[_index], _m.mlNames[_m.mlPop]);
            ModList_SaveFolders(_m.mlFolders);
        } else _m.mlPop = -1;
        return;
    }
    if (!_m.mlOpen || _x < 0 || _x > 400) return;
    if (_y >= 34 && _y <= 60) ModList_SectionClick(_m, _x);
    else if (_y >= 64 && _y < 344) ModList_RowClick(_m, floor((_y - 64) / 28), _x);
}
