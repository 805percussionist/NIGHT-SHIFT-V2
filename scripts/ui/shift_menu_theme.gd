extends RefCounted
const INK := Color("#15191d")
const PANEL := Color("#24292e")
const BRASS := Color("#b99a63")
const IVORY := Color("#eee5d4")
static func surface(bg: Color, edge: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = edge
	s.set_border_width_all(1)
	s.set_corner_radius_all(4)
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s
static func build() -> Theme:
	var t := Theme.new()
	t.default_font_size = 18
	t.set_color("font_color","Label",IVORY)
	t.set_color("font_color","Button",IVORY)
	t.set_color("font_disabled_color","Button",Color("#888888"))
	t.set_stylebox("normal","Button",surface(PANEL,Color("#57534b")))
	t.set_stylebox("hover","Button",surface(Color("#36332d"),BRASS))
	t.set_stylebox("pressed","Button",surface(INK,BRASS))
	t.set_stylebox("focus","Button",surface(Color.TRANSPARENT,BRASS))
	t.set_stylebox("disabled","Button",surface(INK,Color("#333333")))
	t.set_stylebox("panel","PanelContainer",surface(INK,BRASS))
	return t
