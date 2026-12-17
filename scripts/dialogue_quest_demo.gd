extends Control

## Standalone RPG Dialogue Box & Quest Tracker Starter (Godot 4.6, MIT)
## Data-driven branching dialogue + typewriter reveal + reactive Quest Tracker HUD.

var dialogue_nodes := {
	"start": {
		"speaker": "Harbor Master Rowan",
		"role": "Port Authority • Alderhaven",
		"accent": Color("#e0a44b"),
		"text": "Storm rolled in before dawn, traveler. The West Ferry lantern went dark and two supply crates washed past the breakwater. Care to lend a hand?",
		"choices": [
			{"label": "I will relight the West Ferry beacon.", "next": "accept_beacon", "quest_id": "beacon", "quest_state": "active"},
			{"label": "Tell me more about those supply crates.", "next": "ask_crates", "quest_id": "", "quest_state": ""},
			{"label": "I already recovered the harbor manifest.", "next": "complete_manifest", "quest_id": "manifest", "quest_state": "done"}
		]
	},
	"accept_beacon": {
		"speaker": "Harbor Master Rowan",
		"role": "Port Authority • Alderhaven",
		"accent": Color("#e0a44b"),
		"text": "Much obliged! Follow the stone pier west and strike the oil brazier. Your quest log has been updated.",
		"choices": [
			{"label": "Back to start (Demo Reset)", "next": "start", "quest_id": "", "quest_state": ""}
		]
	},
	"ask_crates": {
		"speaker": "Harbor Master Rowan",
		"role": "Port Authority • Alderhaven",
		"accent": Color("#e0a44b"),
		"text": "Sealed pine crates marked with the brass anchor stamp — lantern oil and spare rigging. Bring one back and I will pay coin plus rations.",
		"choices": [
			{"label": "Count me in — I will track down the crates.", "next": "accept_beacon", "quest_id": "crates", "quest_state": "active"},
			{"label": "Let me ask something else.", "next": "start", "quest_id": "", "quest_state": ""}
		]
	},
	"complete_manifest": {
		"speaker": "Harbor Master Rowan",
		"role": "Port Authority • Alderhaven",
		"accent": Color("#5cb874"),
		"text": "Well I will be — dry ink and wax seal intact! Marked complete in your ledger.",
		"choices": [
			{"label": "Back to start (Demo Reset)", "next": "start", "quest_id": "", "quest_state": ""}
		]
	}
}

var quests: Array[Dictionary] = [
	{"id": "manifest", "title": "Recover Harbor Manifest", "step": "Deliver ledger to Rowan", "state": "active"},
	{"id": "beacon", "title": "Relight West Ferry Beacon", "step": "Inspect the western pier", "state": "active"},
	{"id": "crates", "title": "Salvage Breakwater Crates", "step": "Check the tide rocks (0/2)", "state": "optional"}
]

var current_node := "start"
var full_text := ""
var visible_chars_f := 0.0
var speaker_lbl: Label
var role_lbl: Label
var body_lbl: RichTextLabel
var choices_box: VBoxContainer
var quest_list_box: VBoxContainer
var _capture_frames := 0
var _capture_path := ""

func _ready() -> void:
	_build_ui()
	_load_node("start", true)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			_capture_path = arg.substr(10)
			_capture_frames = 4

func _panel_style(bg: Color, border: Color, radius: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	return sb

func _build_ui() -> void:
	# Atmospheric tavern/harbor dusk backdrop
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color("#161d29")
	add_child(bg)

	# Title banner
	var top_bar := PanelContainer.new()
	top_bar.position = Vector2(28, 24)
	top_bar.add_theme_stylebox_override("panel", _panel_style(Color(0.11, 0.14, 0.21, 0.92), Color("#c99d56"), 8))
	add_child(top_bar)
	var top_lbl := Label.new()
	top_lbl.text = "RPG DIALOGUE & QUEST TRACKER STARTER  •  Godot 4.6 MIT"
	top_lbl.add_theme_color_override("font_color", Color("#f5e8cc"))
	top_bar.add_child(top_lbl)

	# Right-side Quest Tracker HUD
	var q_panel := PanelContainer.new()
	q_panel.position = Vector2(896, 24)
	q_panel.custom_minimum_size = Vector2(356, 260)
	q_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.10, 0.13, 0.19, 0.94), Color("#c99d56"), 10))
	add_child(q_panel)

	var q_vbox := VBoxContainer.new()
	q_vbox.add_theme_constant_override("separation", 10)
	q_panel.add_child(q_vbox)

	var q_head := Label.new()
	q_head.text = "ACTIVE QUESTS"
	q_head.add_theme_color_override("font_color", Color("#e8bd6d"))
	q_vbox.add_child(q_head)

	quest_list_box = VBoxContainer.new()
	quest_list_box.add_theme_constant_override("separation", 10)
	q_vbox.add_child(quest_list_box)

	# Bottom Dialogue Box
	var dlg := PanelContainer.new()
	dlg.position = Vector2(48, 396)
	dlg.custom_minimum_size = Vector2(1184, 292)
	dlg.add_theme_stylebox_override("panel", _panel_style(Color(0.11, 0.13, 0.19, 0.96), Color("#d6aa60"), 12))
	add_child(dlg)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 22)
	dlg.add_child(hbox)

	# Stylized Portrait Frame
	var p_frame := PanelContainer.new()
	p_frame.custom_minimum_size = Vector2(148, 148)
	p_frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	p_frame.add_theme_stylebox_override("panel", _panel_style(Color("#27344a"), Color("#e0a44b"), 10))
	hbox.add_child(p_frame)

	var p_lbl := Label.new()
	p_lbl.text = "NPC
PORTRAIT
SLOT"
	p_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p_lbl.add_theme_color_override("font_color", Color("#d6c29d"))
	p_frame.add_child(p_lbl)

	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 8)
	hbox.add_child(right_col)

	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 14)
	right_col.add_child(name_row)

	speaker_lbl = Label.new()
	speaker_lbl.add_theme_font_size_override("font_size", 22)
	speaker_lbl.add_theme_color_override("font_color", Color("#f2c879"))
	name_row.add_child(speaker_lbl)

	role_lbl = Label.new()
	role_lbl.add_theme_color_override("font_color", Color("#98a9be"))
	role_lbl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	name_row.add_child(role_lbl)

	body_lbl = RichTextLabel.new()
	body_lbl.custom_minimum_size = Vector2(0, 74)
	body_lbl.fit_content = true
	body_lbl.add_theme_color_override("default_color", Color("#eef2f7"))
	body_lbl.add_theme_font_size_override("normal_font_size", 18)
	right_col.add_child(body_lbl)

	choices_box = VBoxContainer.new()
	choices_box.add_theme_constant_override("separation", 6)
	right_col.add_child(choices_box)

	_refresh_quests()

func _refresh_quests() -> void:
	for c in quest_list_box.get_children():
		c.queue_free()
	for q in quests:
		var badge := "[ACTIVE]" if q["state"] == "active" else ("[DONE]" if q["state"] == "done" else "[SIDE]")
		var col := Color("#74c78a") if q["state"] == "done" else (Color("#f0d8a8") if q["state"] == "active" else Color("#9aa9bc"))
		var lbl := Label.new()
		lbl.text = "%s %s
    %s" % [badge, q["title"], q["step"]]
		lbl.add_theme_color_override("font_color", col)
		quest_list_box.add_child(lbl)

func _load_node(node_id: String, instant: bool = false) -> void:
	current_node = node_id
	var data: Dictionary = dialogue_nodes[node_id]
	speaker_lbl.text = data["speaker"]
	role_lbl.text = data["role"]
	full_text = data["text"]
	body_lbl.text = full_text
	visible_chars_f = float(full_text.length()) if instant else 0.0
	body_lbl.visible_characters = int(visible_chars_f)

	for c in choices_box.get_children():
		c.queue_free()
	for ch in data["choices"]:
		var btn := Button.new()
		btn.text = "▸  " + ch["label"]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.pressed.connect(func() -> void:
			if ch["quest_id"] != "":
				for q in quests:
					if q["id"] == ch["quest_id"]:
						q["state"] = ch["quest_state"]
				_refresh_quests()
			_load_node(ch["next"], false)
		)
		choices_box.add_child(btn)

func _process(delta: float) -> void:
	if body_lbl.visible_characters < full_text.length():
		visible_chars_f += delta * 55.0
		body_lbl.visible_characters = mini(int(visible_chars_f), full_text.length())

	if _capture_frames > 0:
		_capture_frames -= 1
		if _capture_frames == 0 and _capture_path != "":
			var img := get_viewport().get_texture().get_image()
			img.save_png(_capture_path)
			get_tree().quit()
