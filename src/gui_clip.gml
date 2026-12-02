// Draw GUI uses logical coordinates; GPU scissor uses back-buffer pixels.
function ModList_GuiClip(_previous, _area, _x, _y, _w, _h)
{
	var _left = max(_previous.x, floor(_area.x + _x * _area.sx));
	var _top = max(_previous.y, floor(_area.y + _y * _area.sy));
	var _right = min(_previous.x + _previous.w, ceil(_area.x + (_x + _w) * _area.sx));
	var _bottom = min(_previous.y + _previous.h, ceil(_area.y + (_y + _h) * _area.sy));
	gpu_set_scissor(_left, _top, max(0, _right - _left), max(0, _bottom - _top));
}

function ModList_GuiArea()
{
	var _pos = application_get_position();
	return {x: _pos[0], y: _pos[1],
		sx: (_pos[2] - _pos[0]) / display_get_gui_width(),
		sy: (_pos[3] - _pos[1]) / display_get_gui_height()};
}
