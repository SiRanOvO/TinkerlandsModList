function ModList_UpdateInput(_u,_x,_y) {
    if (_x >= 304 && _x <= 394 && _y >= 4 && _y <= 26) {
        if (_u.task == "") ModList_CheckUpdates(_u);
        return;
    }
    if (_y >= 34 && _y <= 60) {
        if (_x >= 4 && _x <= 195) {
            _u.automatic = !_u.automatic;
            ini_open("modlist.ini");
            ini_write_real("updates","automatic",_u.automatic ? 1 : 0);
            ini_close();
            if (_u.automatic && _u.available > 0) ModList_StartUpdates(_u,-1);
        }
        if (_x >= 204 && _x <= 396 && _u.available > 0) ModList_StartUpdates(_u,-1);
        return;
    }
    if (_x < 288 || _x > 396 || _y < 64 || _y >= 344) return;
    var _at = floor((_y-64)/28);
    if (_at < array_length(_u.rows) && ModList_UpdateEligible(_u.rows[_at])) ModList_StartUpdates(_u,_at);
}

function ModList_UpdateButton(_m,_x,_y,_w,_text,_enabled,_ink,_mx,_my,_bg,_hi) {
    var _hover = _enabled && _mx >= _x && _mx <= _x+_w && _my >= _y && _my <= _y+20;
    var _left = _m.mlPX+_x, _top = _m.mlPY+_y;
    draw_set_color(_hover ? _hi : _bg);
    draw_rectangle(_left,_top,_left+_w,_top+20,false);
    draw_set_color(_enabled ? _ink : make_color_rgb(146,143,166));
    draw_set_halign(fa_center);
    var _scale = min(0.39,(_w-8)/max(1,string_width(_text)));
    draw_text_transformed(_left+_w*0.5,_top+10,_text,_scale,_scale,0);
    draw_set_halign(fa_left);
}

function ModList_UpdateHeader(_m,_mx,_my,_bg,_hi) {
    var _u = _m.mlUpdates;
    var _ink = make_color_rgb(140,220,255);
    var _text = ModList_Text("Updates");
    if (_u.task == "zip") _text = ModList_Text("Updating");
    else if (_u.restart) _text = ModList_Text("Restart");
    else if (_u.available > 0) _text += " ("+string(_u.available)+")";
    if (_u.restart || _u.available > 0) _ink = make_color_rgb(255,213,123);
    if (!_m.mlOpen) {
        if (_u.restart || _u.available > 0 || _u.task == "zip") {
            draw_set_halign(fa_right);
            draw_set_color(_ink);
            draw_text_transformed(_m.mlPX+390,_m.mlPY+15,_text,0.38,0.38,0);
            draw_set_halign(fa_left);
        }
        return;
    }
    if (_m.mlUpdatePage) {
        _text = ModList_Text("Back");
        ModList_UpdateButton(_m,304,5,90,ModList_Text("Check"),_u.task == "" && !_u.restart,c_white,_mx,_my,_bg,_hi);
    }
    ModList_UpdateButton(_m,204,5,94,_text,true,_ink,_mx,_my,_bg,_hi);
}

function ModList_DrawUpdates(_m,_mx,_my,_bg,_hi,_bar) {
    var _u = _m.mlUpdates, _x = _m.mlPX, _y = _m.mlPY;
    var _green = make_color_rgb(125,230,142), _blue = make_color_rgb(140,220,255);
    var _gold = make_color_rgb(255,213,123), _gray = make_color_rgb(174,170,193);
    var _idle = _u.task == "";
    draw_set_color(_bar);
    draw_rectangle(_x,_y+34,_x+400,_y+60,false);
    var _auto = ModList_Text("Auto-update") + "  " + ModList_Text(_u.automatic ? "ON" : "OFF");
    ModList_UpdateButton(_m,4,37,191,_auto,true,_u.automatic ? _green : c_white,_mx,_my,_bg,_hi);
    ModList_UpdateButton(_m,204,37,192,ModList_Text("Update all"),_idle && _u.available > 0,_green,_mx,_my,_bg,_hi);
    for (var _i = 0; _i < 10; _i++) {
        var _ry = 64+_i*28;
        draw_set_alpha(0.95);
        draw_set_color(_bg);
        draw_rectangle(_x,_y+_ry,_x+400,_y+_ry+26,false);
        draw_set_alpha(1);
        if (_i >= array_length(_u.rows)) continue;
        var _r = _u.rows[_i];
        var _name = ModList_Text(_r.item.spec.title);
        var _mid = _y+_ry+13;
        draw_set_color(c_white);
        var _scale = min(0.43,132/max(1,string_width(_name)));
        draw_text_transformed(_x+8,_mid,_name,_scale,_scale,0);
        var _ver = _r.ver;
        if (_r.ver != _r.item.target.version && _r.status != "Current") _ver += " -> " + _r.item.target.version;
        _scale = min(0.37,136/max(1,string_width(_ver)));
        draw_set_halign(fa_center);
        draw_set_color(_r.status == "Current" ? _gray : _gold);
        draw_text_transformed(_x+214,_mid,_ver,_scale,_scale,0);
        draw_set_halign(fa_left);
        var _text = ModList_Text(_r.status);
        if (ModList_UpdateEligible(_r)) {
            var _ink = _r.status == "Update" ? _green : _gold;
            if (_r.status != "Update" && _mx >= 288 && _mx <= 396 && _my >= _ry && _my < _ry+28) _text = ModList_Text("Retry");
            ModList_UpdateButton(_m,288,_ry+3,108,_text,_idle,_ink,_mx,_my,_bar,_hi);
        } else {
            var _ink = _r.status == "Current" ? _gray : (_r.status == "Restart" ? _green : _gold);
            if (_r.status == "Downloading" && _u.last > 0) _text = string(min(100,floor(_u.last*100/_r.item.target.size)))+"%";
            draw_set_halign(fa_center);
            draw_set_color(_ink);
            _scale = min(0.37,105/max(1,string_width(_text)));
            draw_text_transformed(_x+342,_mid,_text,_scale,_scale,0);
            draw_set_halign(fa_left);
        }
    }
    var _status = _u.available > 0 ? "Updates available" : "Up to date";
    if (array_length(_u.rows) == 0) _status = "No supported releases found";
    if (_u.fallback) _status = "Check failed - bundled list";
    if (_u.restart) _status = "Restart the game to apply updates";
    if (_u.failures > 0) _status = _u.restart ? "Restart to apply - some updates failed" : "Some updates failed";
    if (_u.task == "zip") _status = "Updating";
    if (_u.task == "init" || _u.task == "index") _status = "Checking...";
    draw_set_color(_bar);
    draw_rectangle(_x,_y+346,_x+400,_y+368,false);
    draw_set_halign(fa_center);
    draw_set_color(_u.restart || _u.failures > 0 ? _gold : _blue);
    draw_text_transformed(_x+200,_y+357,ModList_Text(_status),0.36,0.36,0);
    draw_set_halign(fa_left);
}
