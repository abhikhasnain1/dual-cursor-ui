@tool
extends Panel

const ManagerScript := preload("res://addons/dual_cursor_ui/scripts/dual_cursor_manager.gd")
const CursorScript := preload("res://addons/dual_cursor_ui/scripts/dual_cursor.gd")
const NavigationPanelScript := preload("res://addons/dual_cursor_ui/scripts/dual_cursor_navigation_panel.gd")
const GridNavigationPanelScript := preload("res://addons/dual_cursor_ui/scripts/dual_cursor_grid_navigation_panel.gd")
const DialoguePanelScript := preload("res://addons/dual_cursor_ui/scripts/dual_cursor_dialogue_panel.gd")
const ToggleAdapterScript := preload("res://addons/dual_cursor_ui/scripts/adapters/dual_cursor_toggle_adapter.gd")
const SliderAdapterScript := preload("res://addons/dual_cursor_ui/scripts/adapters/dual_cursor_slider_adapter.gd")
const OptionAdapterScript := preload("res://addons/dual_cursor_ui/scripts/adapters/dual_cursor_option_adapter.gd")
const SpinBoxAdapterScript := preload("res://addons/dual_cursor_ui/scripts/adapters/dual_cursor_spin_box_adapter.gd")
const DualCursorInputSetup := preload("res://addons/dual_cursor_ui/scripts/dual_cursor_input_setup.gd")
const ThemePresets := preload("res://addons/dual_cursor_ui/scripts/dual_cursor_theme_presets.gd")
const MIN_LAYOUT_SIZE: Vector2 = Vector2(1280, 720)
const COLOR_APP_BG: Color = ThemePresets.SCOREBOARD_BACKGROUND
const COLOR_SURFACE: Color = ThemePresets.SCOREBOARD_SURFACE
const COLOR_ROW: Color = ThemePresets.SCOREBOARD_ROW
const COLOR_TEXT: Color = ThemePresets.SCOREBOARD_TEXT
const COLOR_LABEL: Color = ThemePresets.SCOREBOARD_LABEL
const COLOR_MUTED_TEXT: Color = ThemePresets.SCOREBOARD_MUTED
const COLOR_P1_ACCENT: Color = ThemePresets.SCOREBOARD_PLAYER_1
const COLOR_P2_ACCENT: Color = ThemePresets.SCOREBOARD_PLAYER_2
const COLOR_SHARED_ACCENT: Color = ThemePresets.SCOREBOARD_SHARED

var _manager: Node
var _event_log: RichTextLabel
var _status: Label
var _travel_region: ColorRect
var _event_index: int = 0

func _ready() -> void:
	DualCursorInputSetup.ensure_default_actions(false)
	_configure_root()
	if has_node("DemoRoot"):
		_wire_existing_demo()
		_layout_demo()
		return
	_build_demo()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and has_node("DemoRoot"):
		_layout_demo()

func _wire_existing_demo() -> void:
	_manager = get_node_or_null("DemoRoot/DualCursorManager")
	_event_log = get_node_or_null("DemoRoot/EventLog") as RichTextLabel
	_status = get_node_or_null("DemoRoot/Status") as Label
	_travel_region = get_node_or_null("DemoRoot/CursorTravelRegion") as ColorRect
	if _manager == null:
		return
	_connect_manager_signal("navigation_entered", "_on_navigation_entered")
	_connect_manager_signal("navigation_exited", "_on_navigation_exited")
	_connect_manager_signal("navigation_denied", "_on_navigation_denied")
	_connect_manager_signal("navigation_target_activated", "_on_navigation_target_activated")

func _connect_manager_signal(signal_name: String, method_name: String) -> void:
	var callback: Callable = Callable(self, method_name)
	if not _manager.is_connected(signal_name, callback):
		_manager.connect(signal_name, callback)

func _set_demo_background() -> void:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = COLOR_APP_BG
	add_theme_stylebox_override("panel", style)

func _configure_root() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	set_offsets_preset(Control.PRESET_FULL_RECT)
	custom_minimum_size = Vector2.ZERO
	size = get_viewport_rect().size

func _build_demo() -> void:
	_configure_root()
	_set_demo_background()
	theme = ThemePresets.scoreboard_theme()

	var root: Control = Control.new()
	root.name = "DemoRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.set_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	_travel_region = ColorRect.new()
	_travel_region.name = "CursorTravelRegion"
	_travel_region.color = COLOR_APP_BG
	_travel_region.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_travel_region)

	_manager = Node.new()
	_manager.name = "DualCursorManager"
	_manager.set_script(ManagerScript)
	root.add_child(_manager)
	_manager.connect("navigation_entered", Callable(self, "_on_navigation_entered"))
	_manager.connect("navigation_exited", Callable(self, "_on_navigation_exited"))
	_manager.connect("navigation_denied", Callable(self, "_on_navigation_denied"))
	_manager.connect("navigation_target_activated", Callable(self, "_on_navigation_target_activated"))

	var title: Label = _label("DualCursor UI", Vector2(30, 16), Vector2(760, 40), 30)
	title.name = "Title"
	ThemePresets.style_heading(title, 30, COLOR_TEXT, 1)
	root.add_child(title)

	var p1_region: ColorRect = _region("Player1Region", Vector2(30, 60), Vector2(380, 330), "Player 1 / private", COLOR_P1_ACCENT, COLOR_P1_ACCENT)
	root.add_child(p1_region)
	var p2_region: ColorRect = _region("Player2Region", Vector2(870, 60), Vector2(380, 330), "Player 2 / private", COLOR_P2_ACCENT, COLOR_P2_ACCENT)
	root.add_child(p2_region)
	var shared_region: ColorRect = _region("SharedRegion", Vector2(430, 60), Vector2(420, 590), "Shared", COLOR_SHARED_ACCENT, COLOR_LABEL)
	root.add_child(shared_region)

	_navigation_panel(
		p1_region,
		"P1PrivatePanel",
		Vector2(20, 50),
		Vector2(340, 230),
		"P1 private controller panel",
		"Only Player 1 can enter. Player 2 is denied.",
		0,
		DualCursorNavigationPanel.OccupancyPolicy.ALLOW_MULTIPLE,
		["P1 Inventory", "P1 Skill", "P1 Ready"]
	)
	var p1_dialogue_panel: Control = _dialogue_panel(
		p1_region,
		"P1DialoguePanel",
		Vector2(20, 300),
		Vector2(340, 230),
		"P1 dialogue choices",
		"Player 1 navigates choices without a cursor.",
		0,
		DualCursorNavigationPanel.OccupancyPolicy.ALLOW_MULTIPLE,
		[
			{"id": "p1_ask_ruins", "text": "Ask about the ruins.", "event_type": "choice"},
			{"id": "p1_request_supplies", "text": "Request supplies.", "event_type": "choice"},
			{"id": "p1_leave", "text": "Leave conversation.", "event_type": "choice"}
		]
	)
	p1_dialogue_panel.set("selection_color", COLOR_P1_ACCENT)
	_navigation_panel(
		p2_region,
		"P2PrivatePanel",
		Vector2(20, 50),
		Vector2(340, 230),
		"P2 private controller panel",
		"Only Player 2 can enter. Player 1 is denied.",
		1,
		DualCursorNavigationPanel.OccupancyPolicy.ALLOW_MULTIPLE,
		["P2 Inventory", "P2 Skill", "P2 Ready"]
	)
	var p2_dialogue_panel: Control = _dialogue_panel(
		p2_region,
		"P2DialoguePanel",
		Vector2(20, 300),
		Vector2(340, 230),
		"P2 dialogue choices",
		"Player 2 navigates choices without a cursor.",
		1,
		DualCursorNavigationPanel.OccupancyPolicy.ALLOW_MULTIPLE,
		[
			{"id": "p2_ask_ruins", "text": "Ask about the ruins.", "event_type": "choice"},
			{"id": "p2_request_supplies", "text": "Request supplies.", "event_type": "choice"},
			{"id": "p2_leave", "text": "Leave conversation.", "event_type": "choice"}
		]
	)
	p2_dialogue_panel.set("selection_color", COLOR_P2_ACCENT)
	_navigation_panel(
		shared_region,
		"SharedExclusivePanel",
		Vector2(20, 50),
		Vector2(180, 250),
		"Shared exclusive",
		"Both can enter, one player at a time.",
		-1,
		DualCursorNavigationPanel.OccupancyPolicy.FIRST_PLAYER_LOCKS,
		["Trade", "Inspect", "Take"]
	)
	_navigation_panel(
		shared_region,
		"SharedSimultaneousPanel",
		Vector2(220, 50),
		Vector2(180, 250),
		"Shared simultaneous",
		"Both can enter together. Actions log by player.",
		-1,
		DualCursorNavigationPanel.OccupancyPolicy.ALLOW_MULTIPLE,
		["Attack", "Defend", "Assist"]
	)
	_grid_navigation_panel(
		shared_region,
		"SharedShopGrid",
		Vector2(20, 320),
		Vector2(380, 210),
		"Shared shop grid",
		"Both players can browse actions in a grid.",
		-1,
		DualCursorNavigationPanel.OccupancyPolicy.ALLOW_MULTIPLE,
		["Buy", "Sell", "Repair", "Talk", "Gift", "Leave"],
		3,
		"shop_item_id"
	)
	_adapter_panel(
		shared_region,
		"SharedSettingsAdapters",
		Vector2(20, 540),
		Vector2(380, 170),
		"Shared settings adapters",
		"Widgets report which player used them."
	)

	_status = _label("Move into a panel to switch to controller navigation. B/Circle exits.", Vector2(30, 410), Vector2(800, 42), 13)
	_status.name = "Status"
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size = Vector2(100, 30)
	ThemePresets.style_heading(_status, 13, COLOR_TEXT, 1)
	root.add_child(_status)

	_event_log = RichTextLabel.new()
	_event_log.name = "EventLog"
	_event_log.position = Vector2(30, 462)
	_event_log.size = Vector2(800, 188)
	_event_log.bbcode_enabled = true
	_event_log.fit_content = false
	_event_log.scroll_following = true
	_event_log.add_theme_stylebox_override("normal", ThemePresets.scoreboard_panel_box())
	root.add_child(_event_log)

	var help: Label = _label("Private panels reject the other player. One-at-a-time panels lock to the first player in; together panels let both act. Grid panels move by rows and columns, and the settings are normal Godot widgets that report which player changed them.", Vector2(870, 430), Vector2(380, 110), 13)
	help.name = "Help"
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.custom_minimum_size = Vector2(100, 30)
	ThemePresets.style_body(help, 13, COLOR_MUTED_TEXT)
	root.add_child(help)

	_add_cursor(root, "Cursor1", 0, _travel_region, [], "interact_p1", "cancel_p1", COLOR_P1_ACCENT)
	_add_cursor(root, "Cursor2", 1, _travel_region, [], "interact_p2", "cancel_p2", COLOR_P2_ACCENT)

	_layout_demo()
	call_deferred("_refresh_cursors")
	_log("Demo ready. Try list panels, the shop grid, and the shared settings adapter panel. Press A/Cross to activate, B/Circle to exit.")

func _layout_demo() -> void:
	var root: Control = get_node_or_null("DemoRoot") as Control
	if root == null:
		return

	var viewport_size: Vector2 = get_viewport_rect().size
	if viewport_size.x <= 1.0 or viewport_size.y <= 1.0:
		viewport_size = size

	# Scale the whole layout to the screen, up as well as down, so it stays readable on a TV.
	var layout_scale: float = min(viewport_size.x / MIN_LAYOUT_SIZE.x, viewport_size.y / MIN_LAYOUT_SIZE.y)
	if layout_scale <= 0.0:
		layout_scale = 1.0
	var layout_size: Vector2 = viewport_size / layout_scale

	position = Vector2.ZERO
	size = viewport_size
	root.scale = Vector2(layout_scale, layout_scale)
	root.position = (viewport_size - layout_size * layout_scale) * 0.5
	root.size = layout_size

	if _travel_region:
		_travel_region.position = Vector2.ZERO
		_travel_region.size = layout_size

	var min_side: float = min(layout_size.x, layout_size.y)
	var margin: float = clamp(min_side * 0.035, 18.0, 56.0)
	var gap: float = clamp(min_side * 0.035, 22.0, 64.0)
	var header_h: float = clamp(layout_size.y * 0.06, 34.0, 58.0)
	var bottom_h: float = clamp(layout_size.y * 0.22, 120.0, 230.0)
	var top_y: float = margin + header_h
	var region_h: float = max(260.0, layout_size.y - top_y - bottom_h - gap - margin)
	var content_w: float = max(1.0, layout_size.x - margin * 2.0)
	var side_ratio: float = 0.24 if layout_size.x > layout_size.y * 2.0 else 0.27
	var left_w: float = max(220.0, (content_w - gap * 2.0) * side_ratio)
	var center_w: float = max(360.0, content_w - left_w * 2.0 - gap * 2.0)
	if left_w * 2.0 + center_w + gap * 2.0 > content_w:
		left_w = max(180.0, (content_w - gap * 2.0) * 0.25)
		center_w = max(260.0, content_w - left_w * 2.0 - gap * 2.0)
	var right_w: float = left_w
	var left_x: float = margin
	var center_x: float = left_x + left_w + gap
	var right_x: float = center_x + center_w + gap

	_layout_rect("DemoRoot/Player1Region", Vector2(left_x, top_y), Vector2(left_w, region_h))
	_layout_rect("DemoRoot/SharedRegion", Vector2(center_x, top_y), Vector2(center_w, region_h))
	_layout_rect("DemoRoot/Player2Region", Vector2(right_x, top_y), Vector2(right_w, region_h))
	_layout_rect("DemoRoot/Status", Vector2(margin, top_y + region_h + 10.0), Vector2(left_w + center_w + gap, 34.0))
	_layout_rect("DemoRoot/EventLog", Vector2(margin, top_y + region_h + 50.0), Vector2(left_w + center_w + gap, max(78.0, bottom_h - 64.0)))
	_layout_rect("DemoRoot/Help", Vector2(right_x, top_y + region_h + 10.0), Vector2(right_w, bottom_h - 10.0))

	var title: Control = get_node_or_null("DemoRoot/Title") as Control
	if title:
		title.position = Vector2(margin, 12.0)
		title.size = Vector2(content_w, 30.0)

	var panel_top_y: float = 46.0
	var panel_stack_gap: float = clamp(gap * 0.4, 12.0, 18.0)
	var private_panel_w: float = left_w
	var private_menu_h: float = _panel_content_height(3, 30.0)
	var private_dialogue_h: float = _panel_content_height(3, 30.0)
	var private_second_y: float = panel_top_y + private_menu_h + panel_stack_gap
	_layout_navigation_panel(
		"DemoRoot/Player1Region/P1PrivatePanel",
		Vector2(0.0, panel_top_y),
		Vector2(private_panel_w, private_menu_h)
	)
	_layout_navigation_panel(
		"DemoRoot/Player1Region/P1DialoguePanel",
		Vector2(0.0, private_second_y),
		Vector2(private_panel_w, private_dialogue_h)
	)
	private_panel_w = right_w
	_layout_navigation_panel(
		"DemoRoot/Player2Region/P2PrivatePanel",
		Vector2(0.0, panel_top_y),
		Vector2(private_panel_w, private_menu_h)
	)
	_layout_navigation_panel(
		"DemoRoot/Player2Region/P2DialoguePanel",
		Vector2(0.0, private_second_y),
		Vector2(private_panel_w, private_dialogue_h)
	)

	var shared_inner_w: float = center_w
	var two_col_gap: float = clamp(center_w * 0.02, 14.0, 22.0)
	var shared_col_w: float = (shared_inner_w - two_col_gap) * 0.5
	# On short screens, use slimmer rows and put the shop and settings side by side.
	var compact: bool = region_h < 560.0
	var top_panel_h: float = _panel_content_height(3, 30.0 if compact else 38.0)
	_layout_navigation_panel(
		"DemoRoot/SharedRegion/SharedExclusivePanel",
		Vector2(0.0, panel_top_y),
		Vector2(shared_col_w, top_panel_h)
	)
	_layout_navigation_panel(
		"DemoRoot/SharedRegion/SharedSimultaneousPanel",
		Vector2(shared_col_w + two_col_gap, panel_top_y),
		Vector2(shared_col_w, top_panel_h)
	)
	var shared_grid_y: float = panel_top_y + top_panel_h + panel_stack_gap
	var adapter_h: float = _panel_content_height(4, 30.0)
	var stacked_grid_h: float = region_h - shared_grid_y - adapter_h - panel_stack_gap * 2.0
	if stacked_grid_h >= 140.0:
		_layout_grid_panel(
			"DemoRoot/SharedRegion/SharedShopGrid",
			Vector2(0.0, shared_grid_y),
			Vector2(shared_inner_w, stacked_grid_h)
		)
		_layout_navigation_panel(
			"DemoRoot/SharedRegion/SharedSettingsAdapters",
			Vector2(0.0, shared_grid_y + stacked_grid_h + panel_stack_gap),
			Vector2(shared_inner_w, adapter_h)
		)
	else:
		var lower_h: float = max(150.0, region_h - shared_grid_y - panel_stack_gap)
		_layout_grid_panel(
			"DemoRoot/SharedRegion/SharedShopGrid",
			Vector2(0.0, shared_grid_y),
			Vector2(shared_col_w, lower_h)
		)
		_layout_navigation_panel(
			"DemoRoot/SharedRegion/SharedSettingsAdapters",
			Vector2(shared_col_w + two_col_gap, shared_grid_y),
			Vector2(shared_col_w, lower_h)
		)

	call_deferred("_refresh_cursors")

func _layout_rect(path: String, position_value: Vector2, size_value: Vector2) -> void:
	var control: Control = get_node_or_null(path) as Control
	if control == null:
		return
	control.position = position_value
	control.size = size_value
	if control is ColorRect and control.get_child_count() > 0:
		var frame: Control = control.get_node_or_null("Frame") as Control
		if frame:
			frame.position = Vector2.ZERO
			frame.size = size_value
		var title: Control = control.get_node_or_null("Title") as Control
		if title == null:
			title = control.get_child(0) as Label
		if title:
			title.position = Vector2(0, 16) if frame else Vector2(12, 10)
			title.size = Vector2(size_value.x, 20) if frame else Vector2(size_value.x - 24, 28)

func _layout_navigation_panel(path: String, position_value: Vector2, size_value: Vector2) -> void:
	var panel: Control = get_node_or_null(path) as Control
	if panel == null:
		return
	panel.position = position_value
	panel.size = size_value

	var backing: Control = panel.get_node_or_null("Background") as Control
	if backing:
		backing.position = Vector2.ZERO
		backing.size = size_value

	var title: Control = null
	if panel.get_child_count() > 1:
		title = panel.get_child(1) as Control
	if title:
		title.position = Vector2(14, 10)
		title.size = Vector2(size_value.x - 28, 24)

	var description: Control = null
	if panel.get_child_count() > 2:
		description = panel.get_child(2) as Control
	if description:
		description.position = Vector2(14, 34)
		description.size = Vector2(size_value.x - 28, 30)

	var first_target_index: int = 3
	var target_count: int = max(1, panel.get_child_count() - first_target_index)
	var row_gap: float = 6.0
	var row_h: float = max(26.0, min(42.0, (size_value.y - 70.0 - row_gap * float(target_count - 1)) / float(target_count)))
	var start_y: float = 68.0
	for child_index in range(first_target_index, panel.get_child_count()):
		var target: Control = panel.get_child(child_index) as Control
		if target == null:
			continue
		var target_i: int = child_index - first_target_index
		target.position = Vector2(14, start_y + float(target_i) * (row_h + row_gap))
		target.size = Vector2(size_value.x - 28, row_h)
		target.pivot_offset = target.size * 0.5
		var target_backing: Control = target.get_node_or_null("Background") as Control
		if target_backing:
			target_backing.position = Vector2.ZERO
			target_backing.size = target.size
		var label: Control = null
		if target.get_child_count() > 1:
			label = target.get_child(1) as Control
		if label:
			label.position = Vector2(10, 0)
			label.size = Vector2(target.size.x - 20, target.size.y)

func _layout_grid_panel(path: String, position_value: Vector2, size_value: Vector2) -> void:
	var panel: Control = get_node_or_null(path) as Control
	if panel == null:
		return
	_layout_navigation_panel(path, position_value, size_value)

	var first_target_index: int = 3
	var target_count: int = max(1, panel.get_child_count() - first_target_index)
	var columns: int = max(1, int(panel.get("columns")))
	var rows: int = int(ceil(float(target_count) / float(columns)))
	var gap: float = 6.0
	var start_y: float = 68.0
	var available_w: float = size_value.x - 28.0
	var available_h: float = size_value.y - start_y - 10.0
	var cell_w: float = (available_w - gap * float(columns - 1)) / float(columns)
	var cell_h: float = max(30.0, (available_h - gap * float(rows - 1)) / float(rows))
	for child_index in range(first_target_index, panel.get_child_count()):
		var target: Control = panel.get_child(child_index) as Control
		if target == null:
			continue
		var target_i: int = child_index - first_target_index
		var column: int = target_i % columns
		var row: int = int(target_i / columns)
		target.position = Vector2(14.0 + float(column) * (cell_w + gap), start_y + float(row) * (cell_h + gap))
		target.size = Vector2(cell_w, cell_h)
		target.pivot_offset = target.size * 0.5

func _panel_content_height(target_count: int, row_h: float) -> float:
	var row_gap: float = 6.0
	return 78.0 + row_h * float(target_count) + row_gap * float(max(0, target_count - 1))

func _refresh_cursors() -> void:
	# DualCursor is not a tool script, so its methods can't be called in the editor.
	if Engine.is_editor_hint():
		return
	for cursor_name in ["Cursor1", "Cursor2"]:
		var cursor: Node = get_node_or_null("DemoRoot/%s" % cursor_name)
		if cursor and cursor.has_method("refresh_movement_regions"):
			cursor.refresh_movement_regions()

func _region(node_name: String, position_value: Vector2, size_value: Vector2, title: String, accent: Color, label_color: Color) -> ColorRect:
	var region: ColorRect = ColorRect.new()
	region.name = node_name
	region.position = position_value
	region.size = size_value
	region.color = Color(accent, 0.0)

	var frame: Panel = Panel.new()
	frame.name = "Frame"
	frame.size = size_value
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", ThemePresets.scoreboard_region_box(accent))
	region.add_child(frame)

	var title_label: Label = _label(title, Vector2(0, 16), Vector2(size_value.x, 20), 13)
	title_label.name = "Title"
	ThemePresets.style_heading(title_label, 13, label_color, 3)
	region.add_child(title_label)
	return region

func _navigation_panel(parent: Control, node_name: String, position_value: Vector2, size_value: Vector2, title: String, description: String, owner_player_id: int, occupancy_policy: int, choices: Array, use_buttons: bool = true) -> Control:
	var panel: Control = Control.new()
	panel.name = node_name
	panel.position = position_value
	panel.size = size_value
	panel.set_script(NavigationPanelScript)
	parent.add_child(panel)

	panel.set("owner_player_id", owner_player_id)
	panel.set("occupancy_policy", occupancy_policy)
	panel.set("hit_priority", 50)
	ThemePresets.apply_to_navigation_panel(panel, ThemePresets.SCOREBOARD)

	var backing: Panel = Panel.new()
	backing.name = "Background"
	backing.position = Vector2.ZERO
	backing.size = size_value
	backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backing.add_theme_stylebox_override("panel", ThemePresets.scoreboard_panel_box())
	panel.add_child(backing)

	var title_label: Label = _label(title, Vector2(14, 10), Vector2(size_value.x - 28, 24), 17)
	title_label.name = "Title"
	ThemePresets.style_heading(title_label, 17, COLOR_TEXT)
	panel.add_child(title_label)

	var description_label: Label = _label(description, Vector2(10, 32), Vector2(size_value.x - 20, 36), 12)
	description_label.name = "Description"
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description_label.custom_minimum_size = Vector2(100, 26)
	ThemePresets.style_body(description_label, 12, COLOR_MUTED_TEXT)
	panel.add_child(description_label)

	var target_paths: Array[NodePath] = []
	for i in choices.size():
		var target: Control
		if use_buttons:
			var button: Button = Button.new()
			button.text = str(choices[i])
			_apply_button_theme(button, i + 1)
			target = button
		else:
			target = _dialogue_choice(str(choices[i]), Vector2(size_value.x - 20, 42))
		target.name = "Choice%d" % [i + 1]
		target.position = Vector2(10, 44 + i * 54)
		target.size = Vector2(size_value.x - 20, 42)
		panel.add_child(target)
		target_paths.append(panel.get_path_to(target))

	panel.set("navigation_targets", target_paths)
	return panel

func _grid_navigation_panel(parent: Control, node_name: String, position_value: Vector2, size_value: Vector2, title: String, description: String, owner_player_id: int, occupancy_policy: int, choices: Array, columns: int, metadata_key: String) -> Control:
	var panel: Control = _navigation_panel(parent, node_name, position_value, size_value, title, description, owner_player_id, occupancy_policy, choices, true)
	var target_paths: Array[NodePath] = panel.get("navigation_targets")
	panel.set_script(GridNavigationPanelScript)
	# Changing the script resets its settings, so apply the panel style again.
	ThemePresets.apply_to_navigation_panel(panel, ThemePresets.SCOREBOARD)
	panel.set("owner_player_id", owner_player_id)
	panel.set("occupancy_policy", occupancy_policy)
	panel.set("hit_priority", 50)
	panel.set("columns", columns)
	panel.set("wrap_columns", true)
	panel.set("wrap_rows", false)
	panel.set("skip_disabled_targets", true)
	panel.set("navigation_targets", target_paths)
	for target_path in target_paths:
		var target: Control = panel.get_node_or_null(target_path) as Control
		if target:
			target.set_meta(metadata_key, str(target.name).to_snake_case())
			var number: Node = target.get_node_or_null("Number")
			if number:
				target.remove_child(number)
				number.free()
			ThemePresets.apply_scoreboard_button(target as BaseButton, true)
	return panel

func _dialogue_panel(parent: Control, node_name: String, position_value: Vector2, size_value: Vector2, title: String, description: String, owner_player_id: int, occupancy_policy: int, dialogue_choices: Array) -> Control:
	var panel: Control = Control.new()
	panel.name = node_name
	panel.position = position_value
	panel.size = size_value
	panel.set_script(DialoguePanelScript)
	parent.add_child(panel)

	panel.set("owner_player_id", owner_player_id)
	panel.set("occupancy_policy", occupancy_policy)
	panel.set("hit_priority", 50)
	ThemePresets.apply_to_navigation_panel(panel, ThemePresets.SCOREBOARD)

	var backing: Panel = Panel.new()
	backing.name = "Background"
	backing.position = Vector2.ZERO
	backing.size = size_value
	backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backing.add_theme_stylebox_override("panel", ThemePresets.scoreboard_panel_box())
	panel.add_child(backing)

	var title_label: Label = _label(title, Vector2(14, 10), Vector2(size_value.x - 28, 24), 17)
	title_label.name = "Title"
	ThemePresets.style_heading(title_label, 17, COLOR_TEXT)
	panel.add_child(title_label)

	var description_label: Label = _label(description, Vector2(10, 32), Vector2(size_value.x - 20, 36), 12)
	description_label.name = "Description"
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description_label.custom_minimum_size = Vector2(100, 26)
	ThemePresets.style_body(description_label, 12, COLOR_MUTED_TEXT)
	panel.add_child(description_label)
	panel.set("choice_start_y", 68.0)
	panel.set("choice_row_height", 30.0)
	panel.set("choice_row_gap", 6.0)
	panel.call("set_choices", dialogue_choices)
	var target_paths: Array = panel.get("navigation_targets")
	for i in target_paths.size():
		var target: Button = panel.get_node_or_null(target_paths[i]) as Button
		if target:
			_apply_button_theme(target, i + 1)
	panel.connect("choice_selected", Callable(self, "_on_dialogue_choice_selected"))
	return panel

func _adapter_panel(parent: Control, node_name: String, position_value: Vector2, size_value: Vector2, title: String, description: String) -> Control:
	var panel: Control = Control.new()
	panel.name = node_name
	panel.position = position_value
	panel.size = size_value
	panel.set_script(NavigationPanelScript)
	parent.add_child(panel)

	panel.set("owner_player_id", -1)
	panel.set("occupancy_policy", DualCursorNavigationPanel.OccupancyPolicy.ALLOW_MULTIPLE)
	panel.set("hit_priority", 50)
	ThemePresets.apply_to_navigation_panel(panel, ThemePresets.SCOREBOARD)

	var backing: Panel = Panel.new()
	backing.name = "Background"
	backing.size = size_value
	backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backing.add_theme_stylebox_override("panel", ThemePresets.scoreboard_panel_box())
	panel.add_child(backing)

	var title_label: Label = _label(title, Vector2(14, 10), Vector2(size_value.x - 28, 24), 17)
	title_label.name = "Title"
	ThemePresets.style_heading(title_label, 17, COLOR_TEXT)
	panel.add_child(title_label)

	var description_label: Label = _label(description, Vector2(10, 32), Vector2(size_value.x - 20, 36), 12)
	description_label.name = "Description"
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description_label.custom_minimum_size = Vector2(100, 26)
	ThemePresets.style_body(description_label, 12, COLOR_MUTED_TEXT)
	panel.add_child(description_label)

	var target_paths: Array[NodePath] = []
	var ready: CheckBox = CheckBox.new()
	ready.name = "ReadyToggle"
	ready.text = "Ready toggle"
	ready.set_script(ToggleAdapterScript)
	_apply_button_theme(ready)
	ready.connect("toggled_by_player", Callable(self, "_on_adapter_toggle_changed"))
	panel.add_child(ready)
	target_paths.append(panel.get_path_to(ready))

	var volume: HSlider = HSlider.new()
	volume.name = "VolumeSlider"
	volume.min_value = 0.0
	volume.max_value = 100.0
	volume.step = 5.0
	volume.value = 50.0
	volume.set_script(SliderAdapterScript)
	volume.connect("value_changed_by_player", Callable(self, "_on_adapter_value_changed").bind("volume"))
	ThemePresets.apply_scoreboard_control(volume)
	panel.add_child(volume)
	target_paths.append(panel.get_path_to(volume))

	var category: OptionButton = OptionButton.new()
	category.name = "CategoryOptions"
	category.add_item("Dialogue")
	category.add_item("Inventory")
	category.add_item("Skills")
	category.set_script(OptionAdapterScript)
	category.connect("option_selected_by_player", Callable(self, "_on_adapter_option_selected"))
	ThemePresets.apply_scoreboard_control(category)
	panel.add_child(category)
	target_paths.append(panel.get_path_to(category))

	var quantity: SpinBox = SpinBox.new()
	quantity.name = "QuantitySpinBox"
	quantity.min_value = 1.0
	quantity.max_value = 9.0
	quantity.step = 1.0
	quantity.value = 1.0
	quantity.set_script(SpinBoxAdapterScript)
	quantity.connect("value_changed_by_player", Callable(self, "_on_adapter_value_changed").bind("quantity"))
	ThemePresets.apply_scoreboard_control(quantity)
	panel.add_child(quantity)
	target_paths.append(panel.get_path_to(quantity))

	panel.set("navigation_targets", target_paths)
	return panel

func _dialogue_choice(text: String, size_value: Vector2) -> Control:
	var row: Control = Control.new()
	row.size = size_value
	var backing: Panel = Panel.new()
	backing.name = "Background"
	backing.size = size_value
	backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backing.add_theme_stylebox_override("panel", ThemePresets.scoreboard_box(COLOR_ROW, ThemePresets.SCOREBOARD_LINE, 4))
	row.add_child(backing)
	var label: Label = _label(text, Vector2(10, 0), Vector2(size_value.x - 20, size_value.y), 14)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", COLOR_TEXT)
	row.add_child(label)
	return row

func _apply_button_theme(button: Button, number: int = 0) -> void:
	ThemePresets.apply_scoreboard_button(button, false, number)

func _add_cursor(parent: Node, node_name: String, player_id: int, primary_region: Control, extra_regions: Array[Control], interact_action: String, cancel_action: String, color: Color) -> void:
	var cursor: Sprite2D = Sprite2D.new()
	cursor.name = node_name
	cursor.z_index = 100
	cursor.set_script(CursorScript)
	parent.add_child(cursor)
	cursor.set("player_id", player_id)
	cursor.set("manager_path", cursor.get_path_to(_manager))
	cursor.set("region_node_path", cursor.get_path_to(primary_region))
	cursor.set("interact_action", interact_action)
	cursor.set("cancel_action", cancel_action)
	cursor.set("fallback_cursor_color", color)
	var paths: Array[NodePath] = []
	for region in extra_regions:
		paths.append(cursor.get_path_to(region))
	cursor.set("extra_region_node_paths", paths)

func _label(text: String, position_value: Vector2, size_value: Vector2, font_size: int) -> Label:
	var label: Label = Label.new()
	label.position = position_value
	label.size = size_value
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	return label

func _on_navigation_entered(player_id: int, panel: Control) -> void:
	_log("P%d entered %s" % [player_id + 1, panel.name])

func _on_navigation_exited(player_id: int, panel: Control) -> void:
	_log("P%d exited %s" % [player_id + 1, panel.name])

func _on_navigation_denied(player_id: int, panel: Control, reason: String) -> void:
	var message: String = "P%d cannot enter %s: %s" % [player_id + 1, panel.name, _human_reason(reason)]
	if _status:
		_status.text = "Status: " + message
	_log(message)

func _on_navigation_target_activated(player_id: int, panel: Control, target: Control) -> void:
	_flash_target(target, player_id)
	_log("P%d activated %s > %s" % [player_id + 1, panel.name, target.name])
	if target.has_meta("event_type"):
		var event_type: String = str(target.get_meta("event_type"))
		var event_id: String = str(target.get_meta("choice_id", target.get_meta("event_id", target.get_meta("skill_id", target.name))))
		_log("P%d narrative %s: %s" % [player_id + 1, event_type, event_id])

func _on_dialogue_choice_selected(player_id: int, choice_id: String, choice_data: Dictionary, cursor: Node) -> void:
	_log("P%d dialogue choice: %s" % [player_id + 1, choice_id])

func _on_adapter_toggle_changed(player_id: int, pressed: bool, cursor: Node) -> void:
	_log("P%d changed ReadyToggle to %s" % [player_id + 1, pressed])

func _on_adapter_value_changed(player_id: int, value: float, cursor: Node, label: String) -> void:
	_log("P%d changed %s to %s" % [player_id + 1, label, value])

func _on_adapter_option_selected(player_id: int, index: int, cursor: Node) -> void:
	_log("P%d selected CategoryOptions index %d" % [player_id + 1, index])

func _human_reason(reason: String) -> String:
	if reason.begins_with("occupied_by_player_"):
		return "Player %s is using this panel" % [reason.trim_prefix("occupied_by_player_")]
	if reason.begins_with("owned_by_player_"):
		return "only Player %s can use this panel" % [reason.trim_prefix("owned_by_player_")]
	if reason == "no_navigation_targets":
		return "there are no navigation targets"
	return reason.replace("_", " ")

func _log(message: String) -> void:
	_event_index += 1
	var line: String = "#%03d %s" % [_event_index, message]
	print(line)
	if _event_log:
		_event_log.append_text(line + "\n")
		call_deferred("_scroll_log_to_bottom")

func _scroll_log_to_bottom() -> void:
	if _event_log == null:
		return
	var line_count: int = _event_log.get_line_count()
	if line_count > 0:
		_event_log.scroll_to_line(line_count - 1)

func _flash_target(target: Control, player_id: int) -> void:
	if target == null:
		return
	var original_modulate: Color = target.modulate
	var flash_color: Color = COLOR_P1_ACCENT if player_id == 0 else COLOR_P2_ACCENT
	target.pivot_offset = target.size * 0.5
	target.modulate = flash_color.lightened(0.72)
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(target, "scale", Vector2(0.97, 0.97), 0.08)
	tween.tween_property(target, "scale", Vector2(1.05, 1.05), 0.13)
	tween.parallel().tween_property(target, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.16)
	tween.tween_property(target, "scale", Vector2.ONE, 0.12)
	tween.tween_callback(func() -> void:
		if is_instance_valid(target):
			target.modulate = original_modulate
	)
