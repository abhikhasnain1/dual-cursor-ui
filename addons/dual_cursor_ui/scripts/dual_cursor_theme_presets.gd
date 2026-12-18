class_name DualCursorThemePresets
extends RefCounted

const SCOREBOARD := "scoreboard"
const DEFAULT_LIGHT := "default_light"
const HIGH_CONTRAST := "high_contrast"
const SOFT_COLOR := "soft_color"
const DARK := "dark"

# Scoreboard palette: near-black, square edges, blue for player 1, yellow for player 2.
const SCOREBOARD_BACKGROUND := Color(0.047, 0.051, 0.063, 1.0)
const SCOREBOARD_SURFACE := Color(0.082, 0.090, 0.110, 1.0)
const SCOREBOARD_ROW := Color(0.110, 0.122, 0.149, 1.0)
const SCOREBOARD_ROW_HOVER := Color(0.149, 0.165, 0.200, 1.0)
const SCOREBOARD_LINE := Color(0.149, 0.165, 0.196, 1.0)
const SCOREBOARD_TEXT := Color(0.929, 0.937, 0.949, 1.0)
const SCOREBOARD_LABEL := Color(0.604, 0.627, 0.675, 1.0)
const SCOREBOARD_MUTED := Color(0.486, 0.510, 0.565, 1.0)
const SCOREBOARD_PLAYER_1 := Color(0.180, 0.722, 1.0, 1.0)
const SCOREBOARD_PLAYER_2 := Color(1.0, 0.761, 0.102, 1.0)
const SCOREBOARD_SHARED := Color(0.929, 0.937, 0.949, 1.0)

const FONT_MEDIUM_PATH := "res://addons/dual_cursor_ui/fonts/BarlowSemiCondensed-Medium.ttf"
const FONT_BOLD_PATH := "res://addons/dual_cursor_ui/fonts/BarlowSemiCondensed-Bold.ttf"

static func preset_names() -> PackedStringArray:
	return PackedStringArray([SCOREBOARD, DEFAULT_LIGHT, HIGH_CONTRAST, SOFT_COLOR, DARK])

static func display_name(preset_name: String) -> String:
	match preset_name:
		SCOREBOARD:
			return "Scoreboard"
		DEFAULT_LIGHT:
			return "Light"
		HIGH_CONTRAST:
			return "High Contrast"
		SOFT_COLOR:
			return "Soft Color"
		DARK:
			return "Dark"
	return "Scoreboard"

static func panel_values(preset_name: String) -> Dictionary:
	match preset_name:
		SCOREBOARD:
			return {
				"selection_width": 4.0,
				"selection_padding": 0.0,
				"player_selection_colors": PackedColorArray([SCOREBOARD_PLAYER_1, SCOREBOARD_PLAYER_2]),
				"cursor_colors": PackedColorArray([SCOREBOARD_PLAYER_1, SCOREBOARD_PLAYER_2]),
				"selection_corner_radius": 0,
				"selection_font_color": SCOREBOARD_BACKGROUND,
				"selection_border_color": SCOREBOARD_TEXT,
				"draw_selection_frame": false,
			}
		HIGH_CONTRAST:
			return {
				"selection_width": 10.0,
				"selection_padding": 3.0,
				"player_selection_colors": PackedColorArray([
					Color(0.0, 0.12, 0.95, 1.0),
					Color(0.95, 0.16, 0.0, 1.0),
				]),
				"cursor_colors": PackedColorArray([
					Color(0.0, 0.12, 0.95, 1.0),
					Color(0.95, 0.16, 0.0, 1.0),
				]),
			}
		SOFT_COLOR:
			return {
				"selection_width": 7.0,
				"selection_padding": 3.0,
				"player_selection_colors": PackedColorArray([
					Color(0.15, 0.46, 0.72, 1.0),
					Color(0.74, 0.34, 0.22, 1.0),
				]),
				"cursor_colors": PackedColorArray([
					Color(0.15, 0.46, 0.72, 1.0),
					Color(0.74, 0.34, 0.22, 1.0),
				]),
			}
		DARK:
			return {
				"selection_width": 8.0,
				"selection_padding": 3.0,
				"player_selection_colors": PackedColorArray([
					Color(0.18, 0.72, 1.0, 1.0),
					Color(1.0, 0.46, 0.18, 1.0),
				]),
				"cursor_colors": PackedColorArray([
					Color(0.18, 0.72, 1.0, 1.0),
					Color(1.0, 0.46, 0.18, 1.0),
				]),
			}
	if _is_scoreboard(preset_name):
		return panel_values(SCOREBOARD)
	return {
		"selection_width": 8.0,
		"selection_padding": 2.0,
		"player_selection_colors": PackedColorArray([
			Color(0.0, 0.42, 0.78, 1.0),
			Color(0.86, 0.28, 0.12, 1.0),
		]),
		"cursor_colors": PackedColorArray([
			Color(0.2, 0.72, 1.0, 1.0),
			Color(1.0, 0.45, 0.25, 1.0),
		]),
	}

static func apply_to_navigation_panel(panel: Control, preset_name: String) -> void:
	var values := panel_values(preset_name)
	panel.set("selection_width", values["selection_width"])
	panel.set("selection_padding", values["selection_padding"])
	panel.set("player_selection_colors", values["player_selection_colors"])
	panel.set("selection_corner_radius", values.get("selection_corner_radius", 8))
	panel.set("selection_font_color", values.get("selection_font_color", Color(1.0, 1.0, 1.0, 1.0)))
	panel.set("selection_border_color", values.get("selection_border_color", Color(0.0, 0.0, 0.0, 0.0)))
	panel.set("draw_selection_frame", values.get("draw_selection_frame", true))
	var colors: PackedColorArray = values["player_selection_colors"]
	if not colors.is_empty():
		panel.set("selection_color", colors[0])

static func apply_to_cursor(cursor: Node, player_id: int, preset_name: String) -> void:
	var values := panel_values(preset_name)
	var colors: PackedColorArray = values["cursor_colors"]
	if player_id >= 0 and player_id < colors.size():
		cursor.set("fallback_cursor_color", colors[player_id])

static func apply_to_button(button: BaseButton, preset_name: String) -> void:
	if _is_scoreboard(preset_name):
		apply_scoreboard_button(button)
		return
	var palette := _palette(preset_name)
	button.add_theme_color_override("font_color", palette["text"])
	button.add_theme_color_override("font_hover_color", palette["text_on_accent"])
	button.add_theme_color_override("font_pressed_color", palette["text_on_accent"])
	button.add_theme_color_override("font_focus_color", palette["text_on_accent"])
	button.add_theme_stylebox_override("normal", _style_box(palette["button"], palette["border"], 1, 8))
	button.add_theme_stylebox_override("hover", _style_box(palette["accent"], palette["accent_border"], 4, 8))
	button.add_theme_stylebox_override("pressed", _style_box(palette["pressed"], palette["pressed"], 2, 8))
	button.add_theme_stylebox_override("focus", _style_box(palette["accent"], palette["accent_border"], 4, 8))

static func apply_to_surface(control: Control, preset_name: String) -> void:
	if _is_scoreboard(preset_name):
		if control is Panel:
			(control as Panel).add_theme_stylebox_override("panel", scoreboard_panel_box())
		elif control is PanelContainer:
			(control as PanelContainer).add_theme_stylebox_override("panel", scoreboard_panel_box())
		return
	var palette := _palette(preset_name)
	if control is Panel:
		(control as Panel).add_theme_stylebox_override("panel", _style_box(palette["surface"], palette["border"], 1, 10))
	elif control is PanelContainer:
		(control as PanelContainer).add_theme_stylebox_override("panel", _style_box(palette["surface"], palette["border"], 1, 10))

## Styles a button as a scoreboard row: dark, square, bold capitals with a bar on the left.
## Grid cells are centered with a bar underneath. A number above zero adds a muted row number.
static func apply_scoreboard_button(button: BaseButton, centered: bool = false, number: int = 0) -> void:
	var bar_left: int = 0 if centered else 4
	var bar_bottom: int = 3 if centered else 0
	var normal := scoreboard_box(SCOREBOARD_ROW, SCOREBOARD_LINE, bar_left, 0, 0, bar_bottom)
	var hover := scoreboard_box(SCOREBOARD_ROW_HOVER, SCOREBOARD_TEXT, bar_left, 0, 0, bar_bottom)
	var focus := scoreboard_box(Color(0, 0, 0, 0), SCOREBOARD_TEXT, bar_left, 0, 0, bar_bottom)
	var pressed := scoreboard_box(SCOREBOARD_TEXT, SCOREBOARD_TEXT, bar_left, 0, 0, bar_bottom)
	if number > 0:
		for style in [normal, hover, focus, pressed]:
			(style as StyleBoxFlat).content_margin_left = 44.0
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("hover_pressed", pressed)
	button.add_theme_font_override("font", bold_font())
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", SCOREBOARD_TEXT)
	button.add_theme_color_override("font_hover_color", SCOREBOARD_TEXT)
	button.add_theme_color_override("font_focus_color", SCOREBOARD_TEXT)
	button.add_theme_color_override("font_pressed_color", SCOREBOARD_BACKGROUND)
	button.add_theme_color_override("font_hover_pressed_color", SCOREBOARD_BACKGROUND)
	if button is Button and not button is OptionButton:
		var text_button := button as Button
		text_button.text = text_button.text.to_upper()
		text_button.alignment = HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT
	if number > 0:
		var label := button.get_node_or_null("Number") as Label
		if label == null:
			label = Label.new()
			label.name = "Number"
			button.add_child(label)
		label.text = "%02d" % number
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
		label.offset_left = 14.0
		label.offset_right = 40.0
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		style_body(label, 12, SCOREBOARD_MUTED)

## Styles buttons, sliders and spin boxes in the Scoreboard look. Other controls are left as they are.
static func apply_scoreboard_control(control: Control) -> void:
	if control is BaseButton:
		apply_scoreboard_button(control as BaseButton)
	elif control is Slider:
		var track := scoreboard_box(SCOREBOARD_LINE)
		track.content_margin_top = 3.0
		track.content_margin_bottom = 3.0
		var filled := scoreboard_box(SCOREBOARD_TEXT)
		filled.content_margin_top = 3.0
		filled.content_margin_bottom = 3.0
		control.add_theme_stylebox_override("slider", track)
		control.add_theme_stylebox_override("grabber_area", filled)
		control.add_theme_stylebox_override("grabber_area_highlight", filled)
	elif control is SpinBox:
		# The spin box's text field is an internal child, so it's styled through a theme that is saved with the scene.
		var theme := Theme.new()
		theme.set_stylebox("normal", "LineEdit", scoreboard_box(SCOREBOARD_ROW))
		theme.set_stylebox("focus", "LineEdit", scoreboard_box(Color(0, 0, 0, 0), SCOREBOARD_TEXT, 0, 0, 0, 2))
		theme.set_font("font", "LineEdit", medium_font())
		theme.set_color("font_color", "LineEdit", SCOREBOARD_TEXT)
		theme.set_color("caret_color", "LineEdit", SCOREBOARD_TEXT)
		control.theme = theme

## A square box with optional borders on each side.
static func scoreboard_box(fill: Color, border: Color = Color(0, 0, 0, 0), left: int = 0, top: int = 0, right: int = 0, bottom: int = 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.border_width_left = left
	style.border_width_top = top
	style.border_width_right = right
	style.border_width_bottom = bottom
	style.content_margin_left = 12.0
	style.content_margin_top = 6.0
	style.content_margin_right = 12.0
	style.content_margin_bottom = 6.0
	return style

## The dark card behind each panel, with a thin outline.
static func scoreboard_panel_box() -> StyleBoxFlat:
	var style := scoreboard_box(SCOREBOARD_SURFACE, SCOREBOARD_LINE, 1, 1, 1, 1)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	return style

## A player's area: no fill, just a thick colored rule along the top.
static func scoreboard_region_box(color: Color) -> StyleBoxFlat:
	return scoreboard_box(Color(0, 0, 0, 0), color, 0, 4, 0, 0)

## Bold capitals, optionally with extra space between letters.
static func style_heading(label: Label, font_size: int, color: Color, letter_spacing: int = 0) -> void:
	label.uppercase = true
	if letter_spacing > 0:
		var spaced := FontVariation.new()
		spaced.base_font = bold_font()
		spaced.spacing_glyph = letter_spacing
		label.add_theme_font_override("font", spaced)
	else:
		label.add_theme_font_override("font", bold_font())
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)

## Regular body text.
static func style_body(label: Label, font_size: int, color: Color) -> void:
	label.add_theme_font_override("font", medium_font())
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)

static func medium_font() -> Font:
	return load(FONT_MEDIUM_PATH) as Font

static func bold_font() -> Font:
	return load(FONT_BOLD_PATH) as Font

## The system's monospace font, used for event logs. Only the font names are stored in the scene.
static func monospace_font() -> Font:
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Consolas", "Menlo", "DejaVu Sans Mono", "Liberation Mono", "monospace"])
	return font

## A theme for a whole Scoreboard screen. Set it on the root control so every child uses Barlow and the dark styles.
static func scoreboard_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font = medium_font()
	theme.default_font_size = 14
	theme.set_color("font_color", "Label", SCOREBOARD_TEXT)
	theme.set_font("normal_font", "RichTextLabel", monospace_font())
	theme.set_font_size("normal_font_size", "RichTextLabel", 13)
	theme.set_color("default_color", "RichTextLabel", SCOREBOARD_LABEL)
	theme.set_stylebox("panel", "PopupMenu", scoreboard_panel_box())
	theme.set_stylebox("hover", "PopupMenu", scoreboard_box(SCOREBOARD_ROW_HOVER))
	theme.set_color("font_color", "PopupMenu", SCOREBOARD_TEXT)
	theme.set_color("font_hover_color", "PopupMenu", SCOREBOARD_TEXT)
	return theme

## Main text color for panels styled with a preset.
static func text_color(preset_name: String) -> Color:
	if _is_scoreboard(preset_name):
		return SCOREBOARD_TEXT
	return _palette(preset_name)["text"]

## Secondary text color for panels styled with a preset.
static func muted_color(preset_name: String) -> Color:
	if _is_scoreboard(preset_name):
		return SCOREBOARD_MUTED
	if preset_name == DARK:
		return Color(0.62, 0.67, 0.74, 1.0)
	return Color(0.31, 0.38, 0.48, 1.0)

## Background for small info blocks inside a panel.
static func info_box(preset_name: String) -> StyleBoxFlat:
	if _is_scoreboard(preset_name):
		return scoreboard_box(SCOREBOARD_ROW)
	var palette := _palette(preset_name)
	return _style_box(palette["button"], palette["border"], 1, 8)

# Scoreboard is the default, so unknown preset names fall back to it.
static func _is_scoreboard(preset_name: String) -> bool:
	return preset_name == SCOREBOARD or not preset_names().has(preset_name)

static func _palette(preset_name: String) -> Dictionary:
	match preset_name:
		HIGH_CONTRAST:
			return {
				"surface": Color(1, 1, 1, 1),
				"button": Color(0.98, 0.99, 1.0, 1),
				"border": Color(0.0, 0.0, 0.0, 1),
				"accent": Color(0.0, 0.12, 0.95, 1),
				"accent_border": Color(0.0, 0.0, 0.0, 1),
				"pressed": Color(0.0, 0.0, 0.0, 1),
				"text": Color(0.02, 0.02, 0.02, 1),
				"text_on_accent": Color(1, 1, 1, 1),
			}
		SOFT_COLOR:
			return {
				"surface": Color(0.985, 0.99, 1.0, 1),
				"button": Color(0.96, 0.98, 1.0, 1),
				"border": Color(0.70, 0.78, 0.88, 1),
				"accent": Color(0.15, 0.46, 0.72, 1),
				"accent_border": Color(0.07, 0.22, 0.36, 1),
				"pressed": Color(0.06, 0.24, 0.40, 1),
				"text": Color(0.08, 0.12, 0.18, 1),
				"text_on_accent": Color(1, 1, 1, 1),
			}
		DARK:
			return {
				"surface": Color(0.08, 0.10, 0.14, 1),
				"button": Color(0.12, 0.15, 0.20, 1),
				"border": Color(0.30, 0.36, 0.46, 1),
				"accent": Color(0.18, 0.52, 0.84, 1),
				"accent_border": Color(0.72, 0.88, 1.0, 1),
				"pressed": Color(0.05, 0.20, 0.38, 1),
				"text": Color(0.92, 0.95, 0.98, 1),
				"text_on_accent": Color(1, 1, 1, 1),
			}
	return {
		"surface": Color(1, 1, 1, 0.96),
		"button": Color(0.98, 0.99, 1.0, 1),
		"border": Color(0.68, 0.76, 0.88, 1),
		"accent": Color(0.0, 0.42, 0.78, 1),
		"accent_border": Color(0.0, 0.18, 0.42, 1),
		"pressed": Color(0.02, 0.22, 0.48, 1),
		"text": Color(0.08, 0.12, 0.18, 1),
		"text_on_accent": Color(1, 1, 1, 1),
	}

static func _style_box(fill: Color, border: Color, width: int, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.border_width_left = width
	style.border_width_top = width
	style.border_width_right = width
	style.border_width_bottom = width
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_right = radius
	style.corner_radius_bottom_left = radius
	style.content_margin_left = 10.0
	style.content_margin_top = 6.0
	style.content_margin_right = 10.0
	style.content_margin_bottom = 6.0
	return style
