extends CanvasLayer
class_name UIController

signal dialogue_submitted(npc_id: String, text: String)
signal store_requested()
signal hurry_smiley_requested()
signal start_contest_requested()
signal box_action_completed(msg: String)
signal modal_state_changed(is_open: bool)
signal view_switch_requested()

var audio_mgr: AudioManager

# HUD references
var _loc_label: Label
var _money_label: Label
var _score_label: Label
var _view_btn: Button
var _mute_btn: Button
var _crosshair: ColorRect
var _interact_banner: PanelContainer
var _interact_label: Label
var _toast_box: VBoxContainer
var _smiley_status_pill: PanelContainer
var _smiley_status_label: Label

# Modals
var _intro_panel: Control
var _dialogue_panel: PanelContainer
var _dlg_portrait: TextureRect
var _dlg_title: Label
var _dlg_mode_label: Label
var _dlg_log: RichTextLabel
var _dlg_input: LineEdit
var _dlg_send_btn: Button
var _dlg_extra_btn: Button
var _dlg_side_btn: Button
var _dlg_rag_panel: PanelContainer
var _dlg_rag_text: RichTextLabel
var _active_npc_id: String = ""

var _store_panel: PanelContainer
var _store_buy_list: VBoxContainer
var _store_sell_list: VBoxContainer
var _store_money_lbl: Label

var _inv_panel: PanelContainer
var _inv_list: VBoxContainer

var _journal_panel: PanelContainer
var _journal_text: RichTextLabel
var _journal_name_edit: LineEdit

var _settings_panel: PanelContainer
var _mode_option: OptionButton
var _proxy_url_edit: LineEdit
var _ollama_url_edit: LineEdit
var _ollama_model_edit: LineEdit
var _gemini_key_edit: LineEdit
var _gemini_model_edit: LineEdit
var _inspector_check: CheckBox
var _mute_check: CheckBox

var _box_panel: PanelContainer
var _box_desc: RichTextLabel
var _box_items_vbox: VBoxContainer
var _box_input: LineEdit
var _box_wait_btn: Button
var _box_used_teaspoon: bool = false
var _box_used_shot: bool = false

var _info_panel: PanelContainer
var _info_title: Label
var _info_body: RichTextLabel

var _contest_panel: PanelContainer
var _contest_stage: _ContestStage
var _contest_caption: Label
var _contest_close_btn: Button

var _victory_panel: PanelContainer
var _victory_body: RichTextLabel
var _victory_btn_hud: Button

var _side_wager_panel: PanelContainer
var _side_money_lbl: Label
var _side_stage: _SideWagerStage
var _side_caption: Label
var _side_choices_box: VBoxContainer

var _frog_catch_panel: PanelContainer
var _frog_stage: _FrogCatchStage
var _frog_stats_lbl: Label
var _frog_caption: Label
var _frog_play_btn: Button

var _any_modal_open: bool = true

func _ready() -> void:
	layer = 10
	_build_hud()
	_build_dialogue_modal()
	_build_store_modal()
	_build_inventory_modal()
	_build_journal_modal()
	_build_settings_modal()
	_build_lattice_box_modal()
	_build_info_modal()
	_build_contest_modal()
	_build_victory_modal()
	_build_side_wager_modal()
	_build_frog_catch_modal()
	_build_intro_modal()

	GameState.score_changed.connect(_on_score_changed)
	GameState.money_changed.connect(_on_money_changed)
	GameState.location_changed.connect(_on_location_changed)
	GameState.notification_posted.connect(_on_notification_posted)
	GameState.contest_state_changed.connect(_on_contest_state_changed)
	_refresh_hud()

func _make_panel_style(bg: Color, border: Color, radius: int = 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb

func _style_button(btn: Button, accent: bool = false) -> void:
	var bg := Color(0.55, 0.34, 0.14) if accent else Color(0.28, 0.20, 0.13)
	var hov := Color(0.68, 0.44, 0.18) if accent else Color(0.38, 0.27, 0.17)
	btn.add_theme_stylebox_override("normal", _make_panel_style(bg, Color(0.76, 0.58, 0.30), 6))
	btn.add_theme_stylebox_override("hover", _make_panel_style(hov, Color(0.95, 0.78, 0.40), 6))
	btn.add_theme_stylebox_override("pressed", _make_panel_style(bg.darkened(0.2), Color(0.95, 0.78, 0.40), 6))
	btn.add_theme_color_override("font_color", Color(0.98, 0.94, 0.84))

func _build_hud() -> void:
	var top_bar := PanelContainer.new()
	top_bar.anchor_left = 0.0
	top_bar.anchor_right = 1.0
	top_bar.offset_left = 14
	top_bar.offset_top = 12
	top_bar.offset_right = -14
	top_bar.offset_bottom = 64
	top_bar.add_theme_stylebox_override("panel", _make_panel_style(Color(0.14, 0.10, 0.07, 0.90), Color(0.68, 0.52, 0.26)))
	add_child(top_bar)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 14)
	top_bar.add_child(hbox)

	_loc_label = Label.new()
	_loc_label.text = "Main Street — Angel's Camp"
	_loc_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_loc_label.add_theme_font_size_override("font_size", 17)
	_loc_label.add_theme_color_override("font_color", Color(0.97, 0.90, 0.72))
	hbox.add_child(_loc_label)

	_money_label = Label.new()
	_money_label.add_theme_font_size_override("font_size", 16)
	_money_label.add_theme_color_override("font_color", Color(0.60, 0.92, 0.58))
	hbox.add_child(_money_label)

	_score_label = Label.new()
	_score_label.add_theme_font_size_override("font_size", 16)
	_score_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.36))
	hbox.add_child(_score_label)

	_victory_btn_hud = Button.new()
	_victory_btn_hud.text = "★ Victory Certificate"
	_victory_btn_hud.visible = false
	_style_button(_victory_btn_hud, true)
	_victory_btn_hud.pressed.connect(open_victory_certificate)
	hbox.add_child(_victory_btn_hud)

	_view_btn = Button.new()
	_view_btn.text = "View: 1st Person (V)"
	_style_button(_view_btn, true)
	_view_btn.pressed.connect(func(): view_switch_requested.emit())
	hbox.add_child(_view_btn)

	var inv_btn := Button.new()
	inv_btn.text = "Satchel (I)"
	_style_button(inv_btn)
	inv_btn.pressed.connect(open_inventory)
	hbox.add_child(inv_btn)

	var j_btn := Button.new()
	j_btn.text = "Journal (J)"
	_style_button(j_btn)
	j_btn.pressed.connect(open_journal)
	hbox.add_child(j_btn)

	var set_btn := Button.new()
	set_btn.text = "RAG / Settings"
	_style_button(set_btn)
	set_btn.pressed.connect(open_settings)
	hbox.add_child(set_btn)

	_mute_btn = Button.new()
	_mute_btn.text = "Muted" if GameState.audio_muted else "Music"
	_style_button(_mute_btn)
	_mute_btn.pressed.connect(_toggle_mute_hud)
	hbox.add_child(_mute_btn)

	# Subtle status pill when Smiley is away at the swamp (factual only, zero hints!)
	_smiley_status_pill = PanelContainer.new()
	_smiley_status_pill.anchor_left = 0.5
	_smiley_status_pill.anchor_right = 0.5
	_smiley_status_pill.offset_left = -210
	_smiley_status_pill.offset_right = 210
	_smiley_status_pill.offset_top = 74
	_smiley_status_pill.offset_bottom = 112
	_smiley_status_pill.visible = false
	_smiley_status_pill.add_theme_stylebox_override("panel", _make_panel_style(Color(0.22, 0.14, 0.08, 0.92), Color(0.86, 0.66, 0.28)))
	add_child(_smiley_status_pill)

	_smiley_status_label = Label.new()
	_smiley_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_smiley_status_label.add_theme_color_override("font_color", Color(0.98, 0.90, 0.70))
	_smiley_status_pill.add_child(_smiley_status_label)

	# Bottom interaction prompt
	_interact_banner = PanelContainer.new()
	_interact_banner.anchor_left = 0.5
	_interact_banner.anchor_right = 0.5
	_interact_banner.anchor_top = 1.0
	_interact_banner.anchor_bottom = 1.0
	_interact_banner.offset_left = -220
	_interact_banner.offset_right = 220
	_interact_banner.offset_top = -70
	_interact_banner.offset_bottom = -24
	_interact_banner.visible = false
	_interact_banner.add_theme_stylebox_override("panel", _make_panel_style(Color(0.14, 0.10, 0.06, 0.92), Color(0.90, 0.72, 0.34), 20))
	add_child(_interact_banner)

	_interact_label = Label.new()
	_interact_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_interact_label.add_theme_font_size_override("font_size", 15)
	_interact_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.76))
	_interact_banner.add_child(_interact_label)

	# Controls subtle footer (bottom-left)
	var hint_lbl := Label.new()
	hint_lbl.anchor_top = 1.0
	hint_lbl.anchor_bottom = 1.0
	hint_lbl.offset_left = 18
	hint_lbl.offset_top = -34
	hint_lbl.offset_right = 760
	hint_lbl.offset_bottom = -10
	hint_lbl.text = "Click ground to Walk  •  Click person/object to Interact  •  Drag Mouse to Look  •  V: Switch View  •  WASD also works"
	hint_lbl.add_theme_font_size_override("font_size", 12)
	hint_lbl.add_theme_color_override("font_color", Color(0.96, 0.91, 0.78, 0.82))
	add_child(hint_lbl)

	# Subtle 1st-person center crosshair dot
	_crosshair = ColorRect.new()
	_crosshair.anchor_left = 0.5
	_crosshair.anchor_right = 0.5
	_crosshair.anchor_top = 0.5
	_crosshair.anchor_bottom = 0.5
	_crosshair.offset_left = -3
	_crosshair.offset_right = 3
	_crosshair.offset_top = -3
	_crosshair.offset_bottom = 3
	_crosshair.color = Color(1.0, 0.95, 0.78, 0.65)
	_crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_crosshair)

	# Top-right toast stack
	_toast_box = VBoxContainer.new()
	_toast_box.anchor_left = 1.0
	_toast_box.anchor_right = 1.0
	_toast_box.offset_left = -380
	_toast_box.offset_right = -16
	_toast_box.offset_top = 74
	_toast_box.offset_bottom = 360
	_toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_box.add_theme_constant_override("separation", 8)
	add_child(_toast_box)

func _build_intro_modal() -> void:
	var backdrop := ColorRect.new()
	backdrop.anchor_right = 1.0
	backdrop.anchor_bottom = 1.0
	backdrop.color = Color(0.08, 0.05, 0.03, 0.82)
	add_child(backdrop)
	_intro_panel = backdrop

	var card := PanelContainer.new()
	card.anchor_left = 0.5
	card.anchor_right = 0.5
	card.anchor_top = 0.5
	card.anchor_bottom = 0.5
	card.offset_left = -360
	card.offset_right = 360
	card.offset_top = -235
	card.offset_bottom = 235
	card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.18, 0.13, 0.09, 0.98), Color(0.84, 0.65, 0.30), 12))
	backdrop.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	card.add_child(vbox)

	var title := Label.new()
	title.text = "ANGEL'S CAMP, CALAVERAS COUNTY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.98, 0.84, 0.44))
	vbox.add_child(title)

	var sub := Label.new()
	sub.text = "A Gold-Rush Literary Exploration Game  •  Spring of 1850"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", Color(0.85, 0.78, 0.62))
	vbox.add_child(sub)

	var body := RichTextLabel.new()
	body.bbcode_enabled = true
	body.fit_content = false
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_color_override("default_color", Color(0.95, 0.91, 0.82))
	body.text = (
		"You have just stepped off the stagecoach into the dusty Sierra mining camp of [b]Angel's Camp[/b] with [color=#95e88e]$50[/color] in your pocket.\n\n"
		+ "Talk freely with the folks in the old tavern, the general store, along Angels Creek, and down by the camp-meeting ground. Explore every trail at the edges of town.\n\n"
		+ "[i]No arrows will guide your hand and no hints will tell you how to outwit a local gambler.[/i] What you remember from Mark Twain's story—and what you know of the man himself—is your compass."
	)
	vbox.add_child(body)

	var start_btn := Button.new()
	start_btn.text = "Step Onto Main Street"
	start_btn.custom_minimum_size = Vector2(240, 44)
	start_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_button(start_btn, true)
	start_btn.pressed.connect(func():
		_intro_panel.visible = false
		_sync_modal_state()
		if audio_mgr: audio_mgr.play_ui_click()
	)
	vbox.add_child(start_btn)

func _build_dialogue_modal() -> void:
	_dialogue_panel = PanelContainer.new()
	_dialogue_panel.anchor_left = 0.5
	_dialogue_panel.anchor_right = 0.5
	_dialogue_panel.anchor_top = 1.0
	_dialogue_panel.anchor_bottom = 1.0
	_dialogue_panel.offset_left = -450
	_dialogue_panel.offset_right = 450
	_dialogue_panel.offset_top = -385
	_dialogue_panel.offset_bottom = -20
	_dialogue_panel.visible = false
	_dialogue_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.15, 0.11, 0.08, 0.97), Color(0.80, 0.62, 0.30), 10))
	add_child(_dialogue_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_dialogue_panel.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)

	_dlg_title = Label.new()
	_dlg_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dlg_title.add_theme_font_size_override("font_size", 19)
	_dlg_title.add_theme_color_override("font_color", Color(0.98, 0.85, 0.45))
	header.add_child(_dlg_title)

	_dlg_mode_label = Label.new()
	_dlg_mode_label.add_theme_font_size_override("font_size", 12)
	_dlg_mode_label.add_theme_color_override("font_color", Color(0.75, 0.84, 0.72))
	header.add_child(_dlg_mode_label)

	_dlg_extra_btn = Button.new()
	_dlg_extra_btn.visible = false
	_style_button(_dlg_extra_btn, true)
	_dlg_extra_btn.pressed.connect(_on_dlg_extra_pressed)
	header.add_child(_dlg_extra_btn)

	_dlg_side_btn = Button.new()
	_dlg_side_btn.text = "Side Wagers ($5)"
	_dlg_side_btn.visible = false
	_style_button(_dlg_side_btn)
	_dlg_side_btn.pressed.connect(open_side_wagers)
	header.add_child(_dlg_side_btn)

	var close_btn := Button.new()
	close_btn.text = "Leave (Esc)"
	_style_button(close_btn)
	close_btn.pressed.connect(close_all_modals)
	header.add_child(close_btn)

	var body_row := HBoxContainer.new()
	body_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_row.add_theme_constant_override("separation", 14)
	vbox.add_child(body_row)

	var portrait_frame := PanelContainer.new()
	portrait_frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	portrait_frame.add_theme_stylebox_override("panel", _make_panel_style(Color(0.10, 0.07, 0.05), Color(0.84, 0.66, 0.30), 6))
	body_row.add_child(portrait_frame)

	_dlg_portrait = TextureRect.new()
	_dlg_portrait.custom_minimum_size = Vector2(128, 128)
	_dlg_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dlg_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait_frame.add_child(_dlg_portrait)

	_dlg_log = RichTextLabel.new()
	_dlg_log.bbcode_enabled = true
	_dlg_log.scroll_following = true
	_dlg_log.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dlg_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dlg_log.add_theme_color_override("default_color", Color(0.95, 0.91, 0.83))
	body_row.add_child(_dlg_log)

	# Optional RAG Inspector Strip
	_dlg_rag_panel = PanelContainer.new()
	_dlg_rag_panel.visible = false
	_dlg_rag_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.10, 0.13, 0.12, 0.92), Color(0.40, 0.62, 0.54), 6))
	vbox.add_child(_dlg_rag_panel)

	_dlg_rag_text = RichTextLabel.new()
	_dlg_rag_text.bbcode_enabled = true
	_dlg_rag_text.custom_minimum_size = Vector2(0, 62)
	_dlg_rag_text.add_theme_font_size_override("normal_font_size", 12)
	_dlg_rag_text.add_theme_color_override("default_color", Color(0.76, 0.92, 0.84))
	_dlg_rag_panel.add_child(_dlg_rag_text)

	var input_row := HBoxContainer.new()
	input_row.add_theme_constant_override("separation", 8)
	vbox.add_child(input_row)

	_dlg_input = LineEdit.new()
	_dlg_input.placeholder_text = "Type freely to speak or ask a question... (Press Enter)"
	_dlg_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dlg_input.custom_minimum_size = Vector2(0, 38)
	_dlg_input.text_submitted.connect(func(_t): _submit_dialogue())
	input_row.add_child(_dlg_input)

	_dlg_send_btn = Button.new()
	_dlg_send_btn.text = "Speak"
	_dlg_send_btn.custom_minimum_size = Vector2(96, 38)
	_style_button(_dlg_send_btn, true)
	_dlg_send_btn.pressed.connect(_submit_dialogue)
	input_row.add_child(_dlg_send_btn)

func _build_store_modal() -> void:
	_store_panel = PanelContainer.new()
	_store_panel.anchor_left = 0.5
	_store_panel.anchor_right = 0.5
	_store_panel.anchor_top = 0.5
	_store_panel.anchor_bottom = 0.5
	_store_panel.offset_left = -390
	_store_panel.offset_right = 390
	_store_panel.offset_top = -255
	_store_panel.offset_bottom = 255
	_store_panel.visible = false
	_store_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.16, 0.12, 0.08, 0.98), Color(0.78, 0.60, 0.28), 10))
	add_child(_store_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_store_panel.add_child(vbox)

	var top := HBoxContainer.new()
	vbox.add_child(top)
	var title := Label.new()
	title.text = "Calaveras General Store & Assayer"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.98, 0.85, 0.45))
	top.add_child(title)

	_store_money_lbl = Label.new()
	_store_money_lbl.add_theme_color_override("font_color", Color(0.60, 0.92, 0.58))
	top.add_child(_store_money_lbl)

	var close := Button.new()
	close.text = "Close"
	_style_button(close)
	close.pressed.connect(close_all_modals)
	top.add_child(close)

	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 18)
	vbox.add_child(cols)

	var left_scroll := ScrollContainer.new()
	left_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(left_scroll)
	_store_buy_list = VBoxContainer.new()
	_store_buy_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_store_buy_list.add_theme_constant_override("separation", 6)
	left_scroll.add_child(_store_buy_list)

	var right_scroll := ScrollContainer.new()
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(right_scroll)
	_store_sell_list = VBoxContainer.new()
	_store_sell_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_store_sell_list.add_theme_constant_override("separation", 6)
	right_scroll.add_child(_store_sell_list)

func _build_inventory_modal() -> void:
	_inv_panel = PanelContainer.new()
	_inv_panel.anchor_left = 0.5
	_inv_panel.anchor_right = 0.5
	_inv_panel.anchor_top = 0.5
	_inv_panel.anchor_bottom = 0.5
	_inv_panel.offset_left = -280
	_inv_panel.offset_right = 280
	_inv_panel.offset_top = -220
	_inv_panel.offset_bottom = 220
	_inv_panel.visible = false
	_inv_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.16, 0.12, 0.08, 0.98), Color(0.78, 0.60, 0.28), 10))
	add_child(_inv_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_inv_panel.add_child(vbox)

	var top := HBoxContainer.new()
	vbox.add_child(top)
	var title := Label.new()
	title.text = "Traveler's Satchel"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.98, 0.85, 0.45))
	top.add_child(title)
	var close := Button.new()
	close.text = "Close"
	_style_button(close)
	close.pressed.connect(close_all_modals)
	top.add_child(close)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)
	_inv_list = VBoxContainer.new()
	_inv_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inv_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_inv_list)

func _build_journal_modal() -> void:
	_journal_panel = PanelContainer.new()
	_journal_panel.anchor_left = 0.5
	_journal_panel.anchor_right = 0.5
	_journal_panel.anchor_top = 0.5
	_journal_panel.anchor_bottom = 0.5
	_journal_panel.offset_left = -380
	_journal_panel.offset_right = 380
	_journal_panel.offset_top = -260
	_journal_panel.offset_bottom = 260
	_journal_panel.visible = false
	_journal_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.16, 0.12, 0.08, 0.98), Color(0.84, 0.66, 0.30), 10))
	add_child(_journal_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_journal_panel.add_child(vbox)

	var top := HBoxContainer.new()
	vbox.add_child(top)
	var title := Label.new()
	title.text = "Scholar's Journal & Score Ledger"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.98, 0.85, 0.45))
	top.add_child(title)
	var close := Button.new()
	close.text = "Close"
	_style_button(close)
	close.pressed.connect(close_all_modals)
	top.add_child(close)

	_journal_text = RichTextLabel.new()
	_journal_text.bbcode_enabled = true
	_journal_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_journal_text.add_theme_color_override("default_color", Color(0.95, 0.91, 0.82))
	vbox.add_child(_journal_text)

	var export_row := HBoxContainer.new()
	export_row.add_theme_constant_override("separation", 8)
	vbox.add_child(export_row)

	var nm_lbl := Label.new()
	nm_lbl.text = "Student Name:"
	nm_lbl.add_theme_color_override("font_color", Color(0.95, 0.86, 0.58))
	export_row.add_child(nm_lbl)

	_journal_name_edit = LineEdit.new()
	_journal_name_edit.placeholder_text = "Enter your full name for credit..."
	_journal_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	export_row.add_child(_journal_name_edit)

	var dl_btn := Button.new()
	dl_btn.text = "Download Journal (.txt)"
	_style_button(dl_btn, true)
	dl_btn.pressed.connect(_download_journal_report)
	export_row.add_child(dl_btn)

func _build_settings_modal() -> void:
	_settings_panel = PanelContainer.new()
	_settings_panel.anchor_left = 0.5
	_settings_panel.anchor_right = 0.5
	_settings_panel.anchor_top = 0.5
	_settings_panel.anchor_bottom = 0.5
	_settings_panel.offset_left = -355
	_settings_panel.offset_right = 355
	_settings_panel.offset_top = -275
	_settings_panel.offset_bottom = 275
	_settings_panel.visible = false
	_settings_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.15, 0.12, 0.09, 0.98), Color(0.78, 0.60, 0.30), 10))
	add_child(_settings_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 9)
	_settings_panel.add_child(vbox)

	var top := HBoxContainer.new()
	vbox.add_child(top)
	var title := Label.new()
	title.text = "Hybrid RAG Engine & Audio Settings"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 19)
	title.add_theme_color_override("font_color", Color(0.98, 0.85, 0.45))
	top.add_child(title)
	var close := Button.new()
	close.text = "Close"
	_style_button(close)
	close.pressed.connect(close_all_modals)
	top.add_child(close)

	var note := Label.new()
	note.text = "Default 'Local Offline RAG' costs $0 and runs 100% locally in your browser or desktop. Optionally enable Ollama or Gemini API below."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size", 13)
	note.add_theme_color_override("font_color", Color(0.84, 0.80, 0.70))
	vbox.add_child(note)

	var mode_lbl := Label.new()
	mode_lbl.text = "Dialogue RAG Backend:"
	vbox.add_child(mode_lbl)
	_mode_option = OptionButton.new()
	_mode_option.add_item("Local Offline RAG (Free, Zero API Cost)", 0)
	_mode_option.add_item("Local Ollama LLM + RAG (Free Desktop)", 1)
	_mode_option.add_item("Google Gemini API + RAG (Bring Own Key)", 2)
	_mode_option.add_item("Class Cloudflare AI Proxy (Automatic Gemini)", 3)
	vbox.add_child(_mode_option)

	var px_lbl := Label.new()
	px_lbl.text = "Cloudflare Worker Proxy URL (for Automatic Class AI):"
	vbox.add_child(px_lbl)
	_proxy_url_edit = LineEdit.new()
	_proxy_url_edit.placeholder_text = "https://angels-camp-ai.<your-name>.workers.dev"
	vbox.add_child(_proxy_url_edit)

	var ol_lbl := Label.new()
	ol_lbl.text = "Ollama Endpoint URL & Model:"
	vbox.add_child(ol_lbl)
	var ol_row := HBoxContainer.new()
	vbox.add_child(ol_row)
	_ollama_url_edit = LineEdit.new()
	_ollama_url_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ol_row.add_child(_ollama_url_edit)
	_ollama_model_edit = LineEdit.new()
	_ollama_model_edit.custom_minimum_size = Vector2(140, 0)
	ol_row.add_child(_ollama_model_edit)

	var gem_lbl := Label.new()
	gem_lbl.text = "Gemini API Key (saved locally only) & Model:"
	vbox.add_child(gem_lbl)
	var gem_row := HBoxContainer.new()
	vbox.add_child(gem_row)
	_gemini_key_edit = LineEdit.new()
	_gemini_key_edit.secret = true
	_gemini_key_edit.placeholder_text = "Optional AIza... key"
	_gemini_key_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gem_row.add_child(_gemini_key_edit)
	_gemini_model_edit = LineEdit.new()
	_gemini_model_edit.custom_minimum_size = Vector2(150, 0)
	gem_row.add_child(_gemini_model_edit)

	_inspector_check = CheckBox.new()
	_inspector_check.text = "Show RAG Chunk Inspector in Dialogue (shows retrieved story/lecture chunks)"
	vbox.add_child(_inspector_check)

	_mute_check = CheckBox.new()
	_mute_check.text = "Mute Gold Rush Ambience & Sound Effects"
	vbox.add_child(_mute_check)

	var save_btn := Button.new()
	save_btn.text = "Save Settings"
	_style_button(save_btn, true)
	save_btn.pressed.connect(_save_settings_from_ui)
	vbox.add_child(save_btn)

func _build_lattice_box_modal() -> void:
	_box_panel = PanelContainer.new()
	_box_panel.anchor_left = 0.5
	_box_panel.anchor_right = 0.5
	_box_panel.anchor_top = 0.5
	_box_panel.anchor_bottom = 0.5
	_box_panel.offset_left = -330
	_box_panel.offset_right = 330
	_box_panel.offset_top = -230
	_box_panel.offset_bottom = 230
	_box_panel.visible = false
	_box_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.16, 0.12, 0.08, 0.98), Color(0.80, 0.62, 0.30), 10))
	add_child(_box_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_box_panel.add_child(vbox)

	var top := HBoxContainer.new()
	vbox.add_child(top)
	var title := Label.new()
	title.text = "Jim Smiley's Little Lattice Box"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 19)
	title.add_theme_color_override("font_color", Color(0.98, 0.85, 0.45))
	top.add_child(title)
	var close := Button.new()
	close.text = "Step Back"
	_style_button(close)
	close.pressed.connect(close_all_modals)
	top.add_child(close)

	_box_desc = RichTextLabel.new()
	_box_desc.bbcode_enabled = true
	_box_desc.custom_minimum_size = Vector2(0, 90)
	_box_desc.add_theme_color_override("default_color", Color(0.95, 0.91, 0.82))
	vbox.add_child(_box_desc)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)
	_box_items_vbox = VBoxContainer.new()
	_box_items_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box_items_vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(_box_items_vbox)

	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 8)
	vbox.add_child(act_row)
	_box_input = LineEdit.new()
	_box_input.placeholder_text = "Or type what you do with the frog..."
	_box_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box_input.text_submitted.connect(func(_t): _submit_box_action())
	act_row.add_child(_box_input)

	var act_btn := Button.new()
	act_btn.text = "Do It"
	_style_button(act_btn, true)
	act_btn.pressed.connect(_submit_box_action)
	act_row.add_child(act_btn)

	_box_wait_btn = Button.new()
	_box_wait_btn.text = "Wait for Jim Smiley to Return from the Swamp"
	_box_wait_btn.visible = false
	_style_button(_box_wait_btn)
	_box_wait_btn.pressed.connect(func():
		close_all_modals()
		hurry_smiley_requested.emit()
	)
	vbox.add_child(_box_wait_btn)

func _build_info_modal() -> void:
	_info_panel = PanelContainer.new()
	_info_panel.anchor_left = 0.5
	_info_panel.anchor_right = 0.5
	_info_panel.anchor_top = 0.5
	_info_panel.anchor_bottom = 0.5
	_info_panel.offset_left = -310
	_info_panel.offset_right = 310
	_info_panel.offset_top = -185
	_info_panel.offset_bottom = 185
	_info_panel.visible = false
	_info_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.17, 0.13, 0.09, 0.98), Color(0.80, 0.62, 0.30), 10))
	add_child(_info_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	_info_panel.add_child(vbox)

	_info_title = Label.new()
	_info_title.add_theme_font_size_override("font_size", 20)
	_info_title.add_theme_color_override("font_color", Color(0.98, 0.85, 0.45))
	vbox.add_child(_info_title)

	_info_body = RichTextLabel.new()
	_info_body.bbcode_enabled = true
	_info_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_info_body.add_theme_color_override("default_color", Color(0.95, 0.91, 0.82))
	vbox.add_child(_info_body)

	var ok := Button.new()
	ok.text = "Close"
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_button(ok, true)
	ok.pressed.connect(close_all_modals)
	vbox.add_child(ok)

func _build_contest_modal() -> void:
	_contest_panel = PanelContainer.new()
	_contest_panel.anchor_left = 0.5
	_contest_panel.anchor_right = 0.5
	_contest_panel.anchor_top = 0.5
	_contest_panel.anchor_bottom = 0.5
	_contest_panel.offset_left = -380
	_contest_panel.offset_right = 380
	_contest_panel.offset_top = -245
	_contest_panel.offset_bottom = 245
	_contest_panel.visible = false
	_contest_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.14, 0.10, 0.07, 0.99), Color(0.92, 0.72, 0.30), 12))
	add_child(_contest_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_contest_panel.add_child(vbox)

	var title := Label.new()
	title.text = "THE CALAVERAS COUNTY JUMPING FROG CONTEST"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.40))
	vbox.add_child(title)

	_contest_stage = _ContestStage.new()
	_contest_stage.custom_minimum_size = Vector2(720, 290)
	_contest_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(_contest_stage)

	_contest_caption = Label.new()
	_contest_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_contest_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_contest_caption.add_theme_font_size_override("font_size", 15)
	_contest_caption.add_theme_color_override("font_color", Color(0.98, 0.93, 0.82))
	vbox.add_child(_contest_caption)

	_contest_close_btn = Button.new()
	_contest_close_btn.text = "Continue Exploring Angel's Camp"
	_contest_close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_contest_close_btn.visible = false
	_style_button(_contest_close_btn, true)
	_contest_close_btn.pressed.connect(_on_contest_close_pressed)
	vbox.add_child(_contest_close_btn)

func _on_contest_close_pressed() -> void:
	if GameState.contest_state == GameState.CONTEST_WON:
		open_victory_certificate()
	else:
		close_all_modals()

func _build_victory_modal() -> void:
	_victory_panel = PanelContainer.new()
	_victory_panel.anchor_left = 0.5
	_victory_panel.anchor_right = 0.5
	_victory_panel.anchor_top = 0.5
	_victory_panel.anchor_bottom = 0.5
	_victory_panel.offset_left = -380
	_victory_panel.offset_right = 380
	_victory_panel.offset_top = -265
	_victory_panel.offset_bottom = 265
	_victory_panel.visible = false
	_victory_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.16, 0.11, 0.06, 0.99), Color(1.0, 0.82, 0.30), 14))
	add_child(_victory_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	_victory_panel.add_child(vbox)

	var hdr := Label.new()
	hdr.text = "★  VICTORY IN CALAVERAS COUNTY!  ★"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_size_override("font_size", 24)
	hdr.add_theme_color_override("font_color", Color(1.0, 0.86, 0.34))
	vbox.add_child(hdr)

	var sub := Label.new()
	sub.text = "You Outwitted Jim Smiley & Won the $40 Jumping Frog Contest!"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 15)
	sub.add_theme_color_override("font_color", Color(0.68, 0.96, 0.66))
	vbox.add_child(sub)

	_victory_body = RichTextLabel.new()
	_victory_body.bbcode_enabled = true
	_victory_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_victory_body.add_theme_color_override("default_color", Color(0.96, 0.92, 0.82))
	vbox.add_child(_victory_body)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 16)
	vbox.add_child(btn_row)

	var journal_btn := Button.new()
	journal_btn.text = "View / Download Journal"
	_style_button(journal_btn, true)
	journal_btn.pressed.connect(open_journal)
	btn_row.add_child(journal_btn)

	var dl_cert_btn := Button.new()
	dl_cert_btn.text = "Download Score Report (.txt)"
	_style_button(dl_cert_btn, true)
	dl_cert_btn.pressed.connect(_download_journal_report)
	btn_row.add_child(dl_cert_btn)

	var keep_btn := Button.new()
	keep_btn.text = "Keep Exploring Angel's Camp"
	_style_button(keep_btn)
	keep_btn.pressed.connect(close_all_modals)
	btn_row.add_child(keep_btn)

func _build_side_wager_modal() -> void:
	_side_wager_panel = PanelContainer.new()
	_side_wager_panel.anchor_left = 0.5
	_side_wager_panel.anchor_right = 0.5
	_side_wager_panel.anchor_top = 0.5
	_side_wager_panel.anchor_bottom = 0.5
	_side_wager_panel.offset_left = -410
	_side_wager_panel.offset_right = 410
	_side_wager_panel.offset_top = -280
	_side_wager_panel.offset_bottom = 280
	_side_wager_panel.visible = false
	_side_wager_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.15, 0.11, 0.08, 0.99), Color(0.88, 0.68, 0.30), 12))
	add_child(_side_wager_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_side_wager_panel.add_child(vbox)

	var top := HBoxContainer.new()
	vbox.add_child(top)
	var title := Label.new()
	title.text = "Jim Smiley's Camp Side-Wagers ($5 Stakes)"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 19)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.40))
	top.add_child(title)

	_side_money_lbl = Label.new()
	_side_money_lbl.add_theme_color_override("font_color", Color(0.60, 0.92, 0.58))
	top.add_child(_side_money_lbl)

	var close := Button.new()
	close.text = "Close"
	_style_button(close)
	close.pressed.connect(close_all_modals)
	top.add_child(close)

	_side_stage = _SideWagerStage.new()
	_side_stage.custom_minimum_size = Vector2(780, 190)
	vbox.add_child(_side_stage)

	_side_caption = Label.new()
	_side_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_side_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_side_caption.custom_minimum_size = Vector2(0, 44)
	_side_caption.add_theme_font_size_override("font_size", 14)
	_side_caption.add_theme_color_override("font_color", Color(0.98, 0.93, 0.82))
	vbox.add_child(_side_caption)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)
	_side_choices_box = VBoxContainer.new()
	_side_choices_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_side_choices_box.add_theme_constant_override("separation", 8)
	scroll.add_child(_side_choices_box)

func _build_frog_catch_modal() -> void:
	_frog_catch_panel = PanelContainer.new()
	_frog_catch_panel.anchor_left = 0.5
	_frog_catch_panel.anchor_right = 0.5
	_frog_catch_panel.anchor_top = 0.5
	_frog_catch_panel.anchor_bottom = 0.5
	_frog_catch_panel.offset_left = -400
	_frog_catch_panel.offset_right = 400
	_frog_catch_panel.offset_top = -270
	_frog_catch_panel.offset_bottom = 270
	_frog_catch_panel.visible = false
	_frog_catch_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.11, 0.16, 0.12, 0.99), Color(0.68, 0.80, 0.44), 12))
	add_child(_frog_catch_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_frog_catch_panel.add_child(vbox)

	var top := HBoxContainer.new()
	vbox.add_child(top)
	var title := Label.new()
	title.text = "The Frog Pond — Beneath the Pines & Aspens"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 19)
	title.add_theme_color_override("font_color", Color(0.95, 0.90, 0.56))
	top.add_child(title)

	_frog_stats_lbl = Label.new()
	_frog_stats_lbl.add_theme_color_override("font_color", Color(0.76, 0.96, 0.68))
	top.add_child(_frog_stats_lbl)

	var close := Button.new()
	close.text = "Step Off Dock"
	_style_button(close)
	close.pressed.connect(close_all_modals)
	top.add_child(close)

	_frog_stage = _FrogCatchStage.new()
	_frog_stage.custom_minimum_size = Vector2(760, 330)
	_frog_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(_frog_stage)

	_frog_caption = Label.new()
	_frog_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_frog_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_frog_caption.add_theme_font_size_override("font_size", 14)
	_frog_caption.add_theme_color_override("font_color", Color(0.94, 0.94, 0.84))
	vbox.add_child(_frog_caption)

	_frog_play_btn = Button.new()
	_frog_play_btn.text = "Dip Net & Catch Frogs! (25s)"
	_frog_play_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_button(_frog_play_btn, true)
	_frog_play_btn.pressed.connect(func():
		_frog_play_btn.visible = false
		_frog_stage.start_game(_frog_stats_lbl, _frog_caption, _frog_play_btn, audio_mgr)
	)
	vbox.add_child(_frog_play_btn)

# ---------------- PUBLIC API ----------------

func is_modal_open() -> bool:
	return _any_modal_open

func set_view_mode_label(mode_label: String, is_first_person: bool) -> void:
	if _view_btn:
		_view_btn.text = "View: %s (V)" % mode_label
	if _crosshair:
		_crosshair.visible = is_first_person and not _any_modal_open

func set_interact_prompt(text: String) -> void:
	if _any_modal_open or text.is_empty():
		_interact_banner.visible = false
	else:
		_interact_label.text = text
		_interact_banner.visible = true

func close_all_modals() -> void:
	_dialogue_panel.visible = false
	_store_panel.visible = false
	_inv_panel.visible = false
	_journal_panel.visible = false
	_settings_panel.visible = false
	_box_panel.visible = false
	_info_panel.visible = false
	_contest_panel.visible = false
	_victory_panel.visible = false
	_side_wager_panel.visible = false
	_frog_catch_panel.visible = false
	_active_npc_id = ""
	_sync_modal_state()

func _sync_modal_state() -> void:
	var open := _intro_panel.visible or _dialogue_panel.visible or _store_panel.visible \
		or _inv_panel.visible or _journal_panel.visible or _settings_panel.visible \
		or _box_panel.visible or _info_panel.visible or _contest_panel.visible or _victory_panel.visible or _side_wager_panel.visible or _frog_catch_panel.visible
	_any_modal_open = open
	if open:
		_interact_banner.visible = false
	if _crosshair:
		_crosshair.visible = (not open) and _view_btn != null and _view_btn.text.find("1st Person") != -1
	modal_state_changed.emit(open)

func open_dialogue(npc_id: String, npc_name: String, greeting: String) -> void:
	close_all_modals()
	_active_npc_id = npc_id
	if _dlg_portrait:
		_dlg_portrait.texture = PortraitFactory.get_portrait(npc_id)
	_dlg_title.text = npc_name
	_dlg_mode_label.text = _get_mode_label()
	_dlg_log.clear()
	_dlg_log.append_text("[color=#f2d17b][b]%s:[/b][/color] %s\n\n" % [npc_name, greeting])
	_dlg_rag_panel.visible = GameState.show_rag_inspector
	_dlg_rag_text.text = "[i]RAG Context Inspector ready — ask a question to inspect retrieved BM25 chunks.[/i]"

	_dlg_extra_btn.visible = false
	_dlg_side_btn.visible = (npc_id == "smiley" and GameState.contest_state != GameState.CONTEST_FETCHING)
	if npc_id == "hiram":
		_dlg_extra_btn.text = "Browse Store"
		_dlg_extra_btn.visible = true
	elif npc_id == "pete" and GameState.dog_homage_quest_state == "not_started":
		_dlg_extra_btn.text = "Offer to Help Pete"
		_dlg_extra_btn.visible = true
	elif npc_id == "smiley" and GameState.contest_state == GameState.CONTEST_READY:
		_dlg_extra_btn.text = "Start Jumping Contest!"
		_dlg_extra_btn.visible = true
	elif npc_id == "smiley" and GameState.bug_quest_state == "carrying":
		_dlg_extra_btn.text = "Return Straddle-Bug (+$5)"
		_dlg_extra_btn.visible = true

	_dialogue_panel.visible = true
	_sync_modal_state()
	_dlg_input.clear()
	_dlg_input.grab_focus()

func append_npc_reply(npc_id: String, npc_name: String, reply: String, retrieved: Array, mode_used: String) -> void:
	if _active_npc_id != npc_id or not _dialogue_panel.visible:
		return
	_dlg_title.text = npc_name
	_dlg_mode_label.text = mode_used
	_dlg_log.append_text("[color=#f2d17b][b]%s:[/b][/color] %s\n\n" % [npc_name, reply])
	_dlg_send_btn.disabled = false
	_dlg_input.editable = true
	_dlg_input.grab_focus()

	if GameState.show_rag_inspector:
		_dlg_rag_panel.visible = true
		var lines := "[b]Retrieved RAG Chunks (%s):[/b] " % mode_used
		if retrieved.is_empty():
			lines += "No direct corpus hits (in-character fallback)."
		else:
			var parts: Array = []
			for r in retrieved:
				var c: Dictionary = r["chunk"]
				parts.append("[%s | %.2f]" % [String(c.get("title", "")), float(r["score"])])
			lines += ", ".join(parts)
		_dlg_rag_text.text = lines
	else:
		_dlg_rag_panel.visible = false

	# Update contest button visibility if Smiley just became ready
	if npc_id == "smiley" and GameState.contest_state == GameState.CONTEST_READY:
		_dlg_extra_btn.text = "Start Jumping Contest!"
		_dlg_extra_btn.visible = true

func _submit_dialogue() -> void:
	var txt := _dlg_input.text.strip_edges()
	if txt.is_empty() or _active_npc_id.is_empty():
		return
	_dlg_input.clear()
	_dlg_log.append_text("[color=#a6d8ff][b]You:[/b][/color] %s\n" % txt)
	if GameState.rag_mode != "local":
		_dlg_mode_label.text = "Thinking..."
		_dlg_send_btn.disabled = true
		_dlg_input.editable = false
	dialogue_submitted.emit(_active_npc_id, txt)

func _on_dlg_extra_pressed() -> void:
	if _active_npc_id == "hiram":
		store_requested.emit()
	elif _active_npc_id == "pete" and GameState.dog_homage_quest_state == "not_started":
		_dlg_extra_btn.visible = false
		_dlg_log.append_text("[color=#a6d8ff][b]You:[/b][/color] Need a hand with anything around camp, Pete?\n")
		dialogue_submitted.emit("pete", "Is there a favor or homage for Andrew Jackson's doghouse I can help you with?")
	elif _active_npc_id == "smiley" and GameState.contest_state == GameState.CONTEST_READY:
		close_all_modals()
		start_contest_requested.emit()
	elif _active_npc_id == "smiley" and GameState.bug_quest_state == "carrying":
		_dlg_extra_btn.visible = false
		_dlg_log.append_text("[color=#a6d8ff][b]You:[/b][/color] Look who I found sleeping inside the covered wagon—your lost straddle-bug!\n")
		dialogue_submitted.emit("smiley", "I found your lost straddle-bug sleeping in the covered wagon and brought him back!")

func open_store() -> void:
	close_all_modals()
	_refresh_store_ui()
	_store_panel.visible = true
	_sync_modal_state()

func _refresh_store_ui() -> void:
	_store_money_lbl.text = "Your Pocket: $%d" % GameState.money
	for c in _store_buy_list.get_children():
		c.queue_free()
	for c in _store_sell_list.get_children():
		c.queue_free()

	var buy_hdr := Label.new()
	buy_hdr.text = "For Sale on Hiram's Shelves"
	buy_hdr.add_theme_color_override("font_color", Color(0.95, 0.84, 0.55))
	_store_buy_list.add_child(buy_hdr)

	var store_order := ["cornmeal", "gold_pan", "compass", "tobacco", "quail_shot", "candle"]
	for item_id in store_order:
		var info: Dictionary = GameState.ITEMS[item_id]
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = "%s — $%d" % [String(info["name"]), int(info["price"])]
		lbl.tooltip_text = String(info["desc"])
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
		var btn := Button.new()
		btn.text = "Buy"
		btn.disabled = GameState.money < int(info["price"])
		_style_button(btn)
		btn.pressed.connect(_on_store_buy_pressed.bind(item_id))
		row.add_child(btn)
		_store_buy_list.add_child(row)

	var sell_hdr := Label.new()
	sell_hdr.text = "Your Satchel (Full Refund)"
	sell_hdr.add_theme_color_override("font_color", Color(0.95, 0.84, 0.55))
	_store_sell_list.add_child(sell_hdr)

	var any_sell := false
	for item_id in GameState.inventory.keys():
		var cnt: int = int(GameState.inventory[item_id])
		if cnt <= 0:
			continue
		var info2: Dictionary = GameState.ITEMS[item_id]
		var row2 := HBoxContainer.new()
		var lbl2 := Label.new()
		lbl2.text = "%s (x%d)" % [String(info2["name"]), cnt]
		lbl2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row2.add_child(lbl2)
		if bool(info2.get("sellable", false)):
			any_sell = true
			var sbtn := Button.new()
			sbtn.text = "Sell $%d" % int(info2["price"])
			_style_button(sbtn)
			sbtn.pressed.connect(_on_store_sell_pressed.bind(item_id))
			row2.add_child(sbtn)
		_store_sell_list.add_child(row2)
	if not any_sell:
		var empty_lbl := Label.new()
		empty_lbl.text = "(No sellable supplies yet)"
		empty_lbl.add_theme_color_override("font_color", Color(0.70, 0.66, 0.58))
		_store_sell_list.add_child(empty_lbl)

func _on_store_buy_pressed(item_id: String) -> void:
	if GameState.buy_item(item_id):
		if audio_mgr: audio_mgr.play_coin()
		var item_name := String(GameState.ITEMS[item_id]["name"])
		GameState.notification_posted.emit("Bought: " + item_name, "Added to your satchel.", false)
		_refresh_store_ui()

func _on_store_sell_pressed(item_id: String) -> void:
	if GameState.sell_item(item_id):
		if audio_mgr: audio_mgr.play_coin()
		var item_name := String(GameState.ITEMS[item_id]["name"])
		GameState.notification_posted.emit("Sold: " + item_name, "Full refund returned to your pocket.", false)
		_refresh_store_ui()

func open_inventory() -> void:
	close_all_modals()
	for c in _inv_list.get_children():
		c.queue_free()
	for item_id in GameState.inventory.keys():
		var cnt: int = int(GameState.inventory[item_id])
		if cnt <= 0:
			continue
		var info: Dictionary = GameState.ITEMS[item_id]
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.22, 0.16, 0.11), Color(0.55, 0.42, 0.22), 6))
		var vb := VBoxContainer.new()
		card.add_child(vb)
		var nm := Label.new()
		nm.text = "%s (x%d)" % [String(info["name"]), cnt]
		nm.add_theme_color_override("font_color", Color(0.98, 0.88, 0.58))
		vb.add_child(nm)
		var ds := Label.new()
		ds.text = String(info["desc"])
		ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ds.add_theme_font_size_override("font_size", 13)
		ds.add_theme_color_override("font_color", Color(0.86, 0.82, 0.72))
		vb.add_child(ds)
		_inv_list.add_child(card)
	_inv_panel.visible = true
	_sync_modal_state()

func open_journal() -> void:
	close_all_modals()
	var max_pts := GameState.get_max_possible_score()
	var cash_bonus := GameState.get_cash_bonus()
	var final_pts := GameState.get_final_score()
	var txt := "[b][color=#ffd966]Final Score: %d pts[/color][/b]  [color=#d8cfb8](Milestones: %d / %d pts  +  Cash Bonus: +%d pts for $%d)[/color]\n" % [
		final_pts, GameState.score, max_pts, cash_bonus, GameState.money
	]
	txt += "[color=#b5d6a7]Locations Discovered: %d / 6  •  Milestones Recorded: %d / %d[/color]\n\n" % [
		GameState.discovered_locations.size(),
		GameState.unlocked_achievements.size(),
		GameState.ACHIEVEMENTS.size()
	]
	var categories := ["The Wager", "Side Wagers", "Camp Side-Quests", "The Leonidas Mystery", "The Stranger in White", "Exploration", "Literary Knowledge"]
	for cat in categories:
		txt += "[b][color=#f2c96b]— %s —[/color][/b]\n" % cat
		var found_any := false
		for key in GameState.ACHIEVEMENTS.keys():
			var info: Dictionary = GameState.ACHIEVEMENTS[key]
			if String(info["category"]) != cat:
				continue
			if GameState.unlocked_achievements.has(key):
				found_any = true
				txt += "  [color=#9be894]✓[/color] %s [color=#ffd966](+%d pts)[/color]\n" % [String(info["label"]), int(info["points"])]
		if not found_any:
			txt += "  [i][color=#9a9080]Nothing recorded yet — explore Angel's Camp and speak with the locals.[/color][/i]\n"
		txt += "\n"
	_journal_text.text = txt
	if _journal_name_edit and not GameState.student_name.is_empty():
		_journal_name_edit.text = GameState.student_name
	_journal_panel.visible = true
	_sync_modal_state()

func _download_journal_report() -> void:
	if audio_mgr:
		audio_mgr.play_ui_click()
	var typed_name := _journal_name_edit.text.strip_edges() if _journal_name_edit != null else ""
	var report := GameState.build_journal_report(typed_name)
	var safe_slug := ""
	var raw_nm := GameState.student_name if not GameState.student_name.is_empty() else "Student"
	for i in range(raw_nm.length()):
		var ch := raw_nm[i]
		if (ch >= "a" and ch <= "z") or (ch >= "A" and ch <= "Z") or (ch >= "0" and ch <= "9"):
			safe_slug += ch
		elif ch == " " or ch == "-" or ch == "_":
			safe_slug += "_"
	if safe_slug.is_empty():
		safe_slug = "Student"
	var filename := "Angels_Camp_Journal_%s_%dpts.txt" % [safe_slug, GameState.get_final_score()]
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(report.to_utf8_buffer(), filename, "text/plain")
		_on_notification_posted("Journal Downloaded!", "Saved %s — upload to turn in your score." % filename, false)
	else:
		var path := "user://" + filename
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f != null:
			f.store_string(report)
			f.close()
			_on_notification_posted("Journal Saved!", "Saved locally to %s" % ProjectSettings.globalize_path(path), false)

func open_settings() -> void:
	close_all_modals()
	match GameState.rag_mode:
		"local": _mode_option.selected = 0
		"ollama": _mode_option.selected = 1
		"gemini": _mode_option.selected = 2
		"proxy": _mode_option.selected = 3
	_proxy_url_edit.text = GameState.proxy_url
	_ollama_url_edit.text = GameState.ollama_url
	_ollama_model_edit.text = GameState.ollama_model
	_gemini_key_edit.text = GameState.gemini_api_key
	_gemini_model_edit.text = GameState.gemini_model
	_inspector_check.button_pressed = GameState.show_rag_inspector
	_mute_check.button_pressed = GameState.audio_muted
	_settings_panel.visible = true
	_sync_modal_state()

func _save_settings_from_ui() -> void:
	var prev_key := GameState.gemini_api_key.strip_edges()
	var prev_proxy := GameState.proxy_url.strip_edges()
	match _mode_option.selected:
		0: GameState.rag_mode = "local"
		1: GameState.rag_mode = "ollama"
		2: GameState.rag_mode = "gemini"
		3: GameState.rag_mode = "proxy"
	GameState.proxy_url = _proxy_url_edit.text.strip_edges()
	GameState.ollama_url = _ollama_url_edit.text.strip_edges()
	GameState.ollama_model = _ollama_model_edit.text.strip_edges()
	GameState.gemini_api_key = _gemini_key_edit.text.strip_edges()
	GameState.gemini_model = _gemini_model_edit.text.strip_edges()
	if prev_proxy.is_empty() and not GameState.proxy_url.is_empty() and GameState.rag_mode == "local":
		GameState.rag_mode = "proxy"
	elif prev_key.is_empty() and not GameState.gemini_api_key.is_empty() and GameState.rag_mode == "local":
		GameState.rag_mode = "gemini"
	GameState.user_overrode_mode = true
	GameState.show_rag_inspector = _inspector_check.button_pressed
	GameState.audio_muted = _mute_check.button_pressed
	GameState.save_settings()
	if _mute_btn:
		_mute_btn.text = "Muted" if GameState.audio_muted else "Music"
	_on_notification_posted("Settings Saved", "Active RAG Mode: " + _get_mode_label(), false)
	close_all_modals()

func _toggle_mute_hud() -> void:
	GameState.audio_muted = not GameState.audio_muted
	GameState.save_settings()
	if _mute_btn:
		_mute_btn.text = "Muted" if GameState.audio_muted else "Music"

func open_lattice_box(smiley_is_away: bool) -> void:
	close_all_modals()
	if not GameState.danl_fed_quail_shot:
		_box_used_teaspoon = false
		_box_used_shot = false
	_refresh_lattice_box_ui(smiley_is_away)
	_box_panel.visible = true
	_sync_modal_state()

func _refresh_lattice_box_ui(smiley_is_away: bool) -> void:
	for c in _box_items_vbox.get_children():
		c.queue_free()

	_box_wait_btn.visible = smiley_is_away and GameState.contest_state == GameState.CONTEST_FETCHING
	_box_input.visible = smiley_is_away and GameState.contest_state == GameState.CONTEST_FETCHING

	if not smiley_is_away:
		if GameState.danl_fed_quail_shot:
			_box_desc.text = "Dan'l Webster sits unusually baggy and still inside the lattice box. Jim Smiley stands right beside it."
		else:
			_box_desc.text = "Through the wooden slats, a calm green frog sits blinking on the floor of the little lattice box. Jim Smiley stands right beside his prized jumper, watching with pride."
		return

	if GameState.danl_fed_quail_shot:
		_box_desc.text = "Dan'l Webster sits planted on the floor of the lattice box, looking mighty baggy and solid as an anvil. Smiley is still down by the swamp hunting for your frog."
		return

	_box_desc.text = "Jim Smiley has hurried off down the trail toward the swamp to catch you a frog. His little lattice box sits right in front of you; inside, Dan'l Webster blinks calmly and scratches the side of his head."

	# List player's satchel items neutrally — ZERO hints or highlights!
	var lbl := Label.new()
	lbl.text = "Items in Your Satchel:"
	lbl.add_theme_color_override("font_color", Color(0.92, 0.82, 0.56))
	_box_items_vbox.add_child(lbl)

	for item_id in GameState.inventory.keys():
		var cnt: int = int(GameState.inventory[item_id])
		if cnt <= 0:
			continue
		var info: Dictionary = GameState.ITEMS[item_id]
		var row := HBoxContainer.new()
		var nm := Label.new()
		nm.text = "%s (x%d)" % [String(info["name"]), cnt]
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(nm)
		var ubtn := Button.new()
		ubtn.text = "Use"
		_style_button(ubtn)
		ubtn.pressed.connect(_use_item_on_danl.bind(item_id))
		row.add_child(ubtn)
		_box_items_vbox.add_child(row)

func _use_item_on_danl(item_id: String) -> void:
	if item_id == "teaspoon":
		if not GameState.has_item("quail_shot"):
			_box_desc.text = "You hold the tin teaspoon beside the lattice box—handy for measuring, but you're missing quail shot to spoon into Dan'l Webster!"
			return
		_box_used_teaspoon = true
		if _box_used_shot:
			_complete_feed_danl()
		else:
			_box_desc.text = "You gently lift Dan'l Webster out and prize his mouth open with your tin teaspoon. Now use your Pouch of Quail Shot to fill him up!"
	elif item_id == "quail_shot":
		if not GameState.has_item("teaspoon"):
			_box_desc.text = "You hold the Pouch of Quail Shot, but Dan'l Webster's mouth is too small to pour pellets straight from the pouch—you're missing a teaspoon! (Check inside Angel's Tavern.)"
			return
		_box_used_shot = true
		if _box_used_teaspoon:
			_complete_feed_danl()
		else:
			_box_desc.text = "You open your Pouch of Quail Shot beside the lattice box. Now use your Tin Teaspoon to prize Dan'l Webster's mouth open and spoon the shot in!"
	else:
		var nm := String(GameState.ITEMS[item_id]["name"])
		_box_desc.text = "You show the %s to Dan'l Webster. The modest little frog blinks once and scratches his head indifferently." % nm

func _complete_feed_danl() -> void:
	if GameState.feed_danl_quail_shot():
		if audio_mgr: audio_mgr.play_thud()
		_box_desc.text = "Using your tin teaspoon, you gently prize Dan'l Webster's mouth open and spoon him full of quail shot—pretty near up to his chin—before setting him calmly back in the lattice box. He sits planted solid as an anvil."
		_refresh_lattice_box_ui(true)
		box_action_completed.emit("Dan'l Webster sits unusually heavy inside the box.")

func _submit_box_action() -> void:
	var txt := _box_input.text.strip_edges()
	_box_input.clear()
	if txt.is_empty():
		return
	var low := txt.to_lower()
	var mentions_shot := low.find("shot") != -1 or low.find("quail") != -1 or low.find("lead") != -1 or low.find("pellet") != -1
	var mentions_spoon := low.find("spoon") != -1 or low.find("teaspoon") != -1
	if mentions_shot and mentions_spoon:
		if GameState.has_item("quail_shot") and GameState.has_item("teaspoon"):
			_box_used_teaspoon = true
			_box_used_shot = true
			_complete_feed_danl()
		else:
			_box_desc.text = "You check your satchel, but you need BOTH the Pouch of Quail Shot and the Tin Teaspoon to fill Dan'l Webster!"
	elif mentions_spoon:
		if GameState.has_item("teaspoon"):
			_use_item_on_danl("teaspoon")
		else:
			_box_desc.text = "You pat your pockets, but you don't have a tin teaspoon in your satchel. (Look around inside Angel's Tavern!)"
	elif mentions_shot or low.find("feed") != -1 or low.find("fill") != -1:
		if GameState.has_item("quail_shot"):
			_use_item_on_danl("quail_shot")
		else:
			_box_desc.text = "You pat your pockets, but you don't have any quail shot in your satchel."
	else:
		_box_desc.text = "Dan'l Webster sits peacefully inside the lattice box, blinking calmly."

func open_info(title: String, body_bbcode: String) -> void:
	close_all_modals()
	_info_title.text = title
	_info_body.text = body_bbcode
	_info_panel.visible = true
	_sync_modal_state()

func play_contest_sequence() -> void:
	close_all_modals()
	_contest_panel.visible = true
	_contest_close_btn.visible = false
	_contest_close_btn.text = "Continue Exploring Angel's Camp"
	_sync_modal_state()
	_contest_stage.start_race(GameState.danl_fed_quail_shot, _contest_caption, _contest_close_btn, audio_mgr)

func open_victory_certificate() -> void:
	close_all_modals()
	var max_pts: int = GameState.get_max_possible_score()
	var cash_bonus: int = GameState.get_cash_bonus()
	var final_pts: int = GameState.get_final_score()
	var rank := GameState.get_literary_rank()

	var twain_count := 0
	for k in ["twain_mississippi", "twain_virginia_city", "twain_tom_sawyer", "twain_huck_finn"]:
		if GameState.unlocked_achievements.has(k):
			twain_count += 1
	var side_count := 0
	for k2 in ["wager_nag_won", "wager_bug_won", "wager_birds_played", "quest_dog_homage_posted", "quest_dog_homage_complete", "egg_found_bug", "egg_returned_bug", "mystery_leonidas_parson", "mystery_leonidas_ledger", "mystery_leonidas_smiley", "mystery_leonidas_solved"]:
		if GameState.unlocked_achievements.has(k2):
			side_count += 1

	var extras: Array = []
	if GameState.used_teaspoon_bonus:
		extras.append("✓ Used a proper tin teaspoon (+50 pts)")
	if GameState.pond_cleared_for_champion:
		extras.append("✓ Cleared the pond so only the Golden Champion Jumper remained (+150 pts)")
	var extras_line := ("\n" + "\n".join(extras)) if not extras.is_empty() else ""

	_victory_body.text = (
		"[center][i][color=#f2d17b]\"Well, I don't see no p'ints about that frog that's any better'n any other frog.\"[/color][/i]\n"
		+ "Behind you, Jim Smiley hoists five-pound Dan'l Webster upside down and watches a double handful of quail shot rattle across the tavern boards—you've won the contest and walked off with his $40![/center]\n\n"
		+ "[b][color=#ffd966]SCHOLAR'S FINAL STANDING[/color][/b]\n"
		+ "  • [b]Milestones Score:[/b] %d / %d pts\n"
		+ "  • [b]Pocket Cash Bonus ($%d × 1 pt):[/b] [color=#9be894]+%d pts[/color]\n"
		+ "  • [b]FINAL TOTAL SCORE:[/b] [color=#ffd966]%d pts[/color]\n"
		+ "  • [b]Literary Rank:[/b] [color=#9be894]%s[/color]\n"
		+ "  • [b]Milestones Recorded:[/b] %d / %d%s\n\n"
		+ "[b][color=#f2c96b]EXPLORATION PROGRESS[/color][/b]\n"
		+ "  • Landmarks Discovered: %d / 6\n"
		+ "  • Stranger in White Milestones: %d / 4\n"
		+ "  • Side-Wagers & Quests: %d / 11\n\n"
		+ "[i][color=#c9bfa8]You can keep exploring Angel's Camp to raise your score even higher—click '★ Victory Certificate' in the top bar anytime to reopen or download your report![/color][/i]"
	) % [
		GameState.score, max_pts, GameState.money, cash_bonus, final_pts, rank,
		GameState.unlocked_achievements.size(), GameState.ACHIEVEMENTS.size(),
		extras_line, GameState.discovered_locations.size(), twain_count, side_count
	]
	_victory_panel.visible = true
	_sync_modal_state()
	if audio_mgr:
		audio_mgr.play_victory_fanfare()

func open_side_wagers() -> void:
	close_all_modals()
	_side_wager_panel.visible = true
	_side_stage.set_idle()
	_side_caption.text = "Jim Smiley: \"Any way that suits the other man suits me—just so's there's a fair $5 bet on the table! Pick your side!\""
	_refresh_side_wager_choices()
	_sync_modal_state()

func open_frog_catching() -> void:
	close_all_modals()
	_frog_catch_panel.visible = true
	_frog_play_btn.visible = true
	_frog_play_btn.text = "Clear Out 12 Sluggish Frogs! (20s)"
	if GameState.pond_cleared_for_champion:
		_frog_stats_lbl.text = "✓ Champion Frog Ready in Pond!"
		_frog_caption.text = "Only the glistening Champion Jumper remains on the lily pads beneath the pines and aspens—waiting for whoever comes to catch you a frog! (Play again anytime for fun.)"
	else:
		_frog_stats_lbl.text = "Sluggish Frogs Remaining: 12"
		_frog_caption.text = "Scoop up all 12 fast-diving sluggish mud-frogs in 20 seconds—and DON'T scoop the darting Golden Champion Jumper!"
	_frog_stage.reset_idle()
	_sync_modal_state()

func _refresh_side_wager_choices() -> void:
	_side_money_lbl.text = "Your Pocket: $%d" % GameState.money
	for c in _side_choices_box.get_children():
		c.queue_free()

	var busy := _side_stage.is_running()
	var can_afford := GameState.money >= 5

	_add_wager_card(
		"1. The Fifteen-Minute Nag Race ($5)" + ("  ✓ Won" if GameState.side_wagers_won.has("nag") else ""),
		"Smiley's coughing, asthmatic mare gets a 200-yard head start against Miner Jed's fast bay gelding. Who crosses the finish stand first?",
		"Bet $5 on the Fifteen-Minute Nag",
		"Bet $5 on the Fast Bay Gelding",
		busy or not can_afford,
		func(): _run_side_wager("nag", "nag"),
		func(): _run_side_wager("nag", "gelding")
	)
	_add_wager_card(
		"2. The Straddle-Bug Expedition ($5)" + ("  ✓ Won" if GameState.side_wagers_won.has("bug") else ""),
		"A straddle-bug just started scuttling south. Smiley vows to time where it's bound—will he really follow it all the way to Mexico, or quit halfway?",
		"Bet $5: Smiley Follows It to Mexico",
		"Bet $5: Smiley Gives Up Halfway",
		busy or not can_afford,
		func(): _run_side_wager("bug", "mexico"),
		func(): _run_side_wager("bug", "quit")
	)
	_add_wager_card(
		"3. Two Birds Setting on a Fence ($5)" + ("  ✓ Played" if GameState.side_wagers_won.has("birds") else ""),
		"A Blue Jay (left) and a Brown Sparrow (right) are perched on the corral fence. Which bird flies off first?",
		"Bet $5 on Left Bird (Blue Jay)",
		"Bet $5 on Right Bird (Sparrow)",
		busy or not can_afford,
		func(): _run_side_wager("birds", "left"),
		func(): _run_side_wager("birds", "right")
	)

func _add_wager_card(title_t: String, desc_t: String, btn1_t: String, btn2_t: String, disabled: bool, cb1: Callable, cb2: Callable) -> void:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.21, 0.15, 0.10), Color(0.56, 0.42, 0.22), 6))
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	card.add_child(vb)
	var t := Label.new()
	t.text = title_t
	t.add_theme_font_size_override("font_size", 15)
	t.add_theme_color_override("font_color", Color(0.98, 0.86, 0.48))
	vb.add_child(t)
	var d := Label.new()
	d.text = desc_t
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.add_theme_font_size_override("font_size", 12)
	d.add_theme_color_override("font_color", Color(0.88, 0.84, 0.74))
	vb.add_child(d)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	vb.add_child(row)
	var b1 := Button.new()
	b1.text = btn1_t
	b1.disabled = disabled
	b1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(b1, true)
	b1.pressed.connect(cb1)
	row.add_child(b1)
	var b2 := Button.new()
	b2.text = btn2_t
	b2.disabled = disabled
	b2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(b2)
	b2.pressed.connect(cb2)
	row.add_child(b2)
	_side_choices_box.add_child(card)

func _run_side_wager(kind: String, choice: String) -> void:
	if GameState.money < 5:
		_side_caption.text = "You need at least $5 to place a side wager!"
		return
	if audio_mgr:
		audio_mgr.play_coin()
	_side_stage.start_wager(kind, choice, _side_caption, audio_mgr, func(): _refresh_side_wager_choices())
	_refresh_side_wager_choices()

func _get_mode_label() -> String:
	match GameState.rag_mode:
		"proxy":
			return "Gemini RAG (Class AI)" if not GameState.proxy_url.is_empty() else "Local Offline RAG (No Proxy)"
		"ollama": return "Ollama RAG (%s)" % GameState.ollama_model
		"gemini":
			return "Gemini RAG" if not GameState.gemini_api_key.is_empty() else "Local Offline RAG (No Key)"
		_: return "Local Offline RAG ($0)"

func _refresh_hud() -> void:
	_loc_label.text = GameState.current_location_name
	_money_label.text = "$%d" % GameState.money
	_score_label.text = "%d pts" % GameState.score

func _on_score_changed(_new_score: int, _delta: int, _reason: String) -> void:
	_refresh_hud()
	if audio_mgr:
		audio_mgr.play_points()

func _on_money_changed(_new_money: int) -> void:
	_refresh_hud()

func _on_location_changed(_id: String, loc_name: String) -> void:
	_loc_label.text = loc_name

func _on_contest_state_changed(new_state: String) -> void:
	if new_state == GameState.CONTEST_FETCHING:
		_smiley_status_label.text = "Jim Smiley is down at the swamp catching you a frog..."
		_smiley_status_pill.visible = true
	elif new_state == GameState.CONTEST_READY:
		_smiley_status_label.text = "Jim Smiley has returned with your frog! Speak to him on Main Street."
		_smiley_status_pill.visible = true
	else:
		_smiley_status_pill.visible = false
	if _victory_btn_hud:
		_victory_btn_hud.visible = (new_state == GameState.CONTEST_WON)

func _on_notification_posted(title: String, body: String, is_points: bool) -> void:
	var card := PanelContainer.new()
	var border := Color(1.0, 0.80, 0.25) if is_points else Color(0.65, 0.78, 0.62)
	card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.14, 0.10, 0.06, 0.94), border, 8))
	var vb := VBoxContainer.new()
	card.add_child(vb)
	var t := Label.new()
	t.text = title
	t.add_theme_font_size_override("font_size", 15)
	t.add_theme_color_override("font_color", border)
	vb.add_child(t)
	var b := Label.new()
	b.text = body
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_color_override("font_color", Color(0.95, 0.92, 0.84))
	vb.add_child(b)
	_toast_box.add_child(card)

	var tw := create_tween()
	tw.tween_interval(4.2)
	tw.tween_property(card, "modulate:a", 0.0, 0.7)
	tw.tween_callback(card.queue_free)

# ---------------- ANIMATED JUMPING FROG CONTEST STAGE ----------------
class _ContestStage extends Control:
	var _running: bool = false
	var _danl_heavy: bool = false
	var _t: float = 0.0
	var _phase: int = 0
	var _danl_x: float = 110.0
	var _danl_y: float = 105.0
	var _danl_air: float = 0.0
	var _danl_shrug: float = 0.0
	var _danl_spin: float = 0.0
	var _player_x: float = 110.0
	var _player_y: float = 205.0
	var _player_air: float = 0.0
	var _shot_spilled: bool = false
	var _resolved: bool = false
	var _celebrating: bool = false
	var _confetti: Array = []
	var _caption: Label
	var _close_btn: Button
	var _audio: AudioManager

	func start_race(heavy: bool, cap: Label, btn: Button, aud: AudioManager) -> void:
		_running = true
		_danl_heavy = heavy
		_t = 0.0
		_phase = 0
		_danl_x = 110.0
		_danl_y = 105.0
		_danl_air = 0.0
		_danl_shrug = 0.0
		_danl_spin = 0.0
		_player_x = 110.0
		_player_y = 205.0
		_player_air = 0.0
		_shot_spilled = false
		_resolved = false
		_celebrating = false
		_confetti.clear()
		_caption = cap
		_close_btn = btn
		_audio = aud
		_caption.text = "Jim Smiley: \"Set him alongside of Dan'l, with his fore-paws just even...\""

	func _spawn_confetti() -> void:
		_confetti.clear()
		var colors := [
			Color(1.0, 0.84, 0.24), Color(0.42, 0.92, 0.46),
			Color(0.98, 0.42, 0.32), Color(0.55, 0.85, 1.0),
			Color(1.0, 0.95, 0.72)
		]
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		for i in range(64):
			var ang := rng.randf_range(-PI * 0.95, -PI * 0.05)
			var spd := rng.randf_range(95.0, 270.0)
			_confetti.append({
				"pos": Vector2(rng.randf_range(160.0, 580.0), rng.randf_range(90.0, 210.0)),
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 40.0),
				"col": colors[i % colors.size()],
				"sz": rng.randf_range(4.0, 8.5),
				"rot": rng.randf_range(0.0, TAU),
				"vrot": rng.randf_range(-6.0, 6.0)
			})

	func _process(delta: float) -> void:
		if not _running:
			return
		_t += delta

		if _t < 1.2:
			_caption.text = "Jim Smiley: \"One...\""
		elif _t < 2.2:
			_caption.text = "Jim Smiley: \"Two...\""
		elif _t < 3.1:
			if _phase == 0:
				_phase = 1
				if _audio: _audio.play_croak(0.5)
			_caption.text = "Jim Smiley: \"THREE — JUMP!\""
		elif _t < 5.2:
			var p := clampf((_t - 3.1) / 2.1, 0.0, 1.0)
			if _danl_heavy:
				# Player's swamp frog hops cheerfully across the boards (even farther if you left only the Champion Jumper!)
				var dest_x := 645.0 if GameState.pond_cleared_for_champion else 560.0
				var arc_h := 72.0 if GameState.pond_cleared_for_champion else 52.0
				_player_x = lerpf(110.0, dest_x, p)
				_player_air = absf(sin(p * PI * 3.0))
				_player_y = 205.0 - _player_air * arc_h
				# Dan'l Webster gives a heave, hysts up his shoulders like a Frenchman, and sits solid as an anvil!
				_danl_x = 110.0 + sin(p * PI * 2.0) * 3.0
				_danl_shrug = maxf(0.0, sin(p * PI))
				_danl_y = 105.0 - _danl_shrug * 6.0
				_danl_air = 0.0
				_danl_spin = 0.0
				if _phase == 1 and p > 0.35:
					_phase = 2
					if _audio: _audio.play_thud()
				if GameState.pond_cleared_for_champion:
					_caption.text = "Your Champion Pond Jumper rockets clean across the tavern floor while Dan'l Webster hysts up his shoulders like a Frenchman—planted solid as an anvil!"
				else:
					_caption.text = "Your swamp frog hops right off! Dan'l Webster gives a mighty heave, hysts up his shoulders like a Frenchman—and sits planted solid as an anvil!"
			else:
				# Unweighted Dan'l Webster leaps sky-high whirling like a doughnut!
				_danl_x = lerpf(110.0, 610.0, p)
				_danl_air = sin(p * PI)
				_danl_y = 105.0 - _danl_air * 86.0
				_danl_spin = p * TAU
				_danl_shrug = 0.0
				var p_dest := 575.0 if GameState.pond_cleared_for_champion else 340.0
				_player_x = lerpf(110.0, p_dest, p)
				_player_air = absf(sin(p * PI * 2.0))
				_player_y = 205.0 - _player_air * (62.0 if GameState.pond_cleared_for_champion else 38.0)
				if GameState.pond_cleared_for_champion:
					_caption.text = "What a race! Your Champion Pond Jumper nearly catches him, yet unweighted Dan'l Webster whirls like a doughnut and edges it out by a hair!"
				else:
					_caption.text = "Dan'l Webster springs sky-high, whirling through the air like a doughnut, and lands flat-footed far ahead of your swamp frog!"
		elif not _resolved:
			_danl_air = 0.0
			_danl_shrug = 0.0
			_danl_spin = 0.0
			_player_air = 0.0
			_resolved = true
			if _danl_heavy:
				_shot_spilled = true
				_celebrating = true
				_spawn_confetti()
				if _audio: _audio.play_victory_fanfare()
				GameState.adjust_money(80) # Return $40 stake + Smiley's $40
				GameState.set_contest_state(GameState.CONTEST_WON)
				GameState.unlock_achievement("story_win_contest")
				_caption.text = "★ YOU WON THE $40 CONTEST! ★ You grin and say, \"Well, I don't see no p'ints about that frog better'n any other frog.\" Behind you, Smiley hoists Dan'l upside down—\"Why, blame my cats, if he don't weigh five pound!\"—and out pours a double handful of quail shot!"
				_close_btn.text = "★ Claim Your $40 & View Victory Certificate ★"
			else:
				GameState.set_contest_state(GameState.CONTEST_LOST)
				var extra := " Even the Champion Jumper you left in the pond fell an inch short of Dan'l Webster's three months of education!" if GameState.pond_cleared_for_champion else ""
				_caption.text = "JIM SMILEY WINS!" + extra + " Dan'l Webster outjumped your frog fair and square. Smiley pockets the $40 with a grin. (Talk to Smiley to try a rematch anytime.)"
				_close_btn.text = "Return to Angel's Camp (Try Again)"
			_close_btn.visible = true
		elif _celebrating:
			for c in _confetti:
				var vel: Vector2 = c["vel"]
				vel.y += 220.0 * delta
				vel.x *= 0.992
				c["vel"] = vel
				var p2: Vector2 = c["pos"] + vel * delta
				if p2.y > size.y + 12.0:
					p2.y = -10.0
					p2.x = fmod(p2.x + 173.0, maxf(100.0, size.x))
					c["vel"] = Vector2(vel.x * 0.4, randf_range(35.0, 95.0))
				c["pos"] = p2
				c["rot"] = float(c["rot"]) + float(c["vrot"]) * delta

		queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		# Tavern floorboards arena
		draw_rect(r, Color(0.36, 0.25, 0.16))
		for y in range(24, int(size.y), 28):
			draw_line(Vector2(0, y), Vector2(size.x, y), Color(0.24, 0.16, 0.10), 1.5)
		# Starting & finish chalk lines
		draw_line(Vector2(135, 20), Vector2(135, size.y - 20), Color(0.95, 0.92, 0.84, 0.75), 3.0)
		draw_line(Vector2(540, 20), Vector2(540, size.y - 20), Color(0.95, 0.80, 0.35, 0.75), 3.0)
		draw_string(ThemeDB.fallback_font, Vector2(96, 26), "START", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.96, 0.92, 0.82))
		draw_string(ThemeDB.fallback_font, Vector2(512, 26), "FINISH", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.98, 0.84, 0.40))

		# Lane labels
		draw_string(ThemeDB.fallback_font, Vector2(16, 110), "Dan'l Webster", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.96, 0.86, 0.56))
		draw_string(ThemeDB.fallback_font, Vector2(16, 210), "Your Frog", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.72, 0.96, 0.74))

		# Ground shadows
		draw_circle(Vector2(_danl_x, 124), 22.0 if _danl_heavy else 16.0, Color(0, 0, 0, 0.25))
		draw_circle(Vector2(_player_x, 224), 16.0, Color(0, 0, 0, 0.25))

		# Illustrated animated bullfrogs!
		var player_col := Color(0.76, 0.72, 0.18) if GameState.pond_cleared_for_champion else Color(0.30, 0.64, 0.26)
		_draw_frog(Vector2(_danl_x, _danl_y), _danl_heavy, _danl_air, _danl_shrug, _danl_spin, Color(0.24, 0.54, 0.20))
		_draw_frog(Vector2(_player_x, _player_y), false, _player_air, 0.0, 0.0, player_col)

		# Spilled quail shot pellets after Smiley turns Dan'l upside down!
		if _shot_spilled:
			for sx in [-22, -14, -6, 3, 11, 19, -10, 6, 15, 24]:
				draw_circle(Vector2(_danl_x + float(sx), 126.0 + float(absi(int(sx)) % 5)), 3.0, Color(0.24, 0.26, 0.30))

		# Celebratory Gold-Rush confetti burst & Victory Banner when player wins!
		if _celebrating:
			for c in _confetti:
				var cp: Vector2 = c["pos"]
				var csz: float = float(c["sz"])
				draw_set_transform(cp, float(c["rot"]), Vector2.ONE)
				draw_rect(Rect2(-csz * 0.6, -csz * 0.35, csz * 1.2, csz * 0.7), c["col"])
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			var banner := Rect2(size.x * 0.5 - 235.0, 14.0, 470.0, 42.0)
			draw_rect(banner, Color(0.14, 0.09, 0.04, 0.90))
			draw_rect(banner, Color(1.0, 0.84, 0.28), false, 2.5)
			draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.5 - 205.0, 41.0), "★  CHAMPION OF CALAVERAS COUNTY! (+$40)  ★", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(1.0, 0.88, 0.36))

	func _draw_frog(pos: Vector2, heavy: bool, air: float, shrug: float, spin: float, base_col: Color) -> void:
		draw_set_transform(pos, spin, Vector2.ONE)
		var dark_col := base_col.darkened(0.38)
		var belly_col := Color(0.84, 0.86, 0.56)
		var plump := 1.38 if heavy else 1.0

		# Muscular hind leg (folded when sitting, stretched straight back mid-leap!)
		var kick := air * 18.0
		var knee := Vector2(-13.0 - kick * 0.4, 3.0 + air * 5.0)
		var ankle := Vector2(-20.0 - kick, 14.0 + air * 4.0)
		draw_line(Vector2(-8, 4), knee, dark_col, 7.5)
		draw_line(knee, ankle, base_col, 5.5)
		# Webbed hind foot toes
		draw_line(ankle, ankle + Vector2(-8, 2), dark_col, 2.5)
		draw_line(ankle, ankle + Vector2(-6, 6), dark_col, 2.5)
		draw_line(ankle, ankle + Vector2(-2, 7), dark_col, 2.5)

		# Sloped amphibian body & baggy quail-shot belly!
		var body_pts := PackedVector2Array([
			Vector2(-16, 8), Vector2(-12, -8 - shrug * 5.0), Vector2(4, -12 - shrug * 6.0),
			Vector2(18, -5 - shrug * 3.0), Vector2(20, 4), Vector2(8, 12 * plump), Vector2(-10, 12 * plump)
		])
		draw_colored_polygon(body_pts, base_col)
		# Pale cream belly & throat
		var belly_pts := PackedVector2Array([
			Vector2(-8, 7), Vector2(12, 3), Vector2(18, 5), Vector2(7, 13 * plump), Vector2(-8, 12 * plump)
		])
		draw_colored_polygon(belly_pts, belly_col)
		# Leopard bullfrog spots on back
		draw_circle(Vector2(-5, -3 - shrug * 3.0), 3.2, dark_col)
		draw_circle(Vector2(3, -6 - shrug * 4.0), 2.6, dark_col)
		draw_circle(Vector2(-10, 3), 2.5, dark_col)

		# Front foreleg & webbed fore-paws ("with his fore-paws just even")
		var sh_y := -1.0 - shrug * 5.0
		var paw := Vector2(13.0 + air * 4.0, 14.0 - air * 4.0)
		draw_line(Vector2(8, sh_y), Vector2(12, 7), base_col, 4.5)
		draw_line(Vector2(12, 7), paw, dark_col, 3.5)
		draw_line(paw, paw + Vector2(6, 1), dark_col, 2.0)
		draw_line(paw, paw + Vector2(5, 4), dark_col, 2.0)

		# Wide frog smile & nostril
		draw_line(Vector2(9, 1 - shrug * 2.0), Vector2(19, 0 - shrug * 2.0), dark_col, 1.8)
		draw_circle(Vector2(16, -4 - shrug * 2.0), 1.2, dark_col)

		# Prominent bulging golden frog eye on top of head!
		var eye_p := Vector2(10, -13 - shrug * 5.0)
		draw_circle(eye_p, 6.2, base_col)
		draw_circle(eye_p + Vector2(1, -0.5), 4.6, Color(0.96, 0.80, 0.20))
		draw_circle(eye_p + Vector2(2, -0.5), 2.3, Color(0.06, 0.06, 0.08))
		draw_circle(eye_p + Vector2(1.2, -1.8), 1.0, Color(1.0, 1.0, 1.0))

		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# ---------------- ANIMATED SIDE-WAGERS STAGE (NAG, STRADDLE-BUG, FENCE BIRDS) ----------------
class _SideWagerStage extends Control:
	var _kind: String = "idle" # "idle", "nag", "bug", "birds"
	var _choice: String = ""
	var _running: bool = false
	var _resolved: bool = false
	var _t: float = 0.0
	var _outcome: String = ""
	var _caption: Label
	var _audio: AudioManager
	var _on_done: Callable

	func is_running() -> bool:
		return _running

	func set_idle() -> void:
		_kind = "idle"
		_running = false
		_resolved = false
		queue_redraw()

	func start_wager(kind: String, choice: String, cap: Label, aud: AudioManager, on_done: Callable) -> void:
		_kind = kind
		_choice = choice
		_running = true
		_resolved = false
		_t = 0.0
		_caption = cap
		_audio = aud
		_on_done = on_done
		match kind:
			"nag":
				_outcome = "nag" if randf() < 0.5 else "gelding"
				_caption.text = "They're off! Miner Jed's fast bay gelding gives the Fifteen-Minute Nag a head start—and pulls even mid-track..."
			"bug":
				_outcome = "mexico" if randf() < 0.5 else "quit"
				_caption.text = "The little straddle-bug starts scuttling south down the dusty road—and Jim Smiley pulls his hat down and marches right behind it!"
			"birds":
				_outcome = "left" if randf() < 0.5 else "right"
				_caption.text = "Two little birds perch silently on the split-rail corral fence. Smiley watches like a hawk—which one will take flight first?"
		queue_redraw()

	func _process(delta: float) -> void:
		if not _running:
			return
		_t += delta
		var dur := 3.6 if _kind == "nag" else 3.2
		if _kind == "nag" and _t > 2.0 and _t < dur:
			if _outcome == "nag":
				_caption.text = "At the fag-end of the race, the Fifteen-Minute Nag gets desperate—coughing, sneezing, scattering her legs limber, and surging forward!"
			else:
				_caption.text = "Oh! The Fifteen-Minute Nag hits a terrible wheezing fit near the finish while Miner Jed's fast Bay Gelding thunders ahead!"
		elif _kind == "bug" and _t > 1.7 and _t < dur:
			if _outcome == "mexico":
				_caption.text = "Past Sonora, past the foothills, past the desert—Smiley refuses to quit until he follows that bug clean to Mexico!"
			else:
				_caption.text = "Wait—halfway down the dusty trail, that sneaky straddle-bug dives straight under a granite boulder and disappears! Smiley stops dead in his tracks!"
		elif _kind == "birds" and _t > 1.8 and _t < dur:
			var label := "Blue Jay (Left)" if _outcome == "left" else "Brown Sparrow (Right)"
			_caption.text = "FLAP! The %s shoots off the corral fence into the Sierra sky!" % label

		if _t >= dur and not _resolved:
			_resolved = true
			_running = false
			_resolve_wager()
			if _on_done.is_valid():
				_on_done.call()
		queue_redraw()

	func _resolve_wager() -> void:
		var won := (_choice == _outcome)
		if _kind == "nag":
			if won:
				GameState.adjust_money(5)
				GameState.side_wagers_won["nag"] = true
				GameState.unlock_achievement("wager_nag_won")
				if _audio: _audio.play_coin()
				if _outcome == "nag":
					_caption.text = "YOU WIN $5! The Fifteen-Minute Nag pulled off her legendary asthmatic comeback and crossed the finish a neck ahead!"
				else:
					_caption.text = "YOU WIN $5! Miner Jed's fast Bay Gelding beat the coughing Fifteen-Minute Nag clean to the finish post!"
			else:
				GameState.adjust_money(-5)
				if _audio: _audio.play_thud()
				if _outcome == "nag":
					_caption.text = "SMILEY WINS $5! Just when your gelding looked unstoppable, the wheezing Fifteen-Minute Nag burst past at the fag-end by a neck!"
				else:
					_caption.text = "SMILEY WINS $5! The Nag's asthma got the best of her this time—the Bay Gelding crossed first! Smiley grins: \"That's the thrill of chance!\""
		elif _kind == "bug":
			if won:
				GameState.adjust_money(5)
				GameState.side_wagers_won["bug"] = true
				GameState.unlock_achievement("wager_bug_won")
				if _audio: _audio.play_coin()
				if _outcome == "mexico":
					_caption.text = "YOU WIN $5! Sure enough—stubborn Jim Smiley marched right behind that straddle-bug clean to the Mexico border!"
				else:
					_caption.text = "YOU WIN $5! That straddle-bug vanished under a boulder halfway down the trail, forcing even Jim Smiley to throw up his hands!"
			else:
				GameState.adjust_money(-5)
				if _audio: _audio.play_thud()
				if _outcome == "mexico":
					_caption.text = "SMILEY WINS $5! He really did march behind that straddle-bug all the way to the Mexico border just to settle the bet!"
				else:
					_caption.text = "SMILEY WINS $5! The sneaky straddle-bug vanished under a rock halfway—Smiley laughs and pockets the $5!"
		elif _kind == "birds":
			GameState.side_wagers_won["birds"] = true
			GameState.unlock_achievement("wager_birds_played")
			if won:
				GameState.adjust_money(5)
				if _audio: _audio.play_coin()
				_caption.text = "YOU WIN $5! Your bird took flight first! Smiley laughs and slaps his knee—\"Fair and square, stranger!\""
			else:
				GameState.adjust_money(-5)
				if _audio: _audio.play_thud()
				_caption.text = "SMILEY WINS $5! The other bird beat yours off the fence—Smiley's uncommon lucky, ain't he?"

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		# Warm Gold-Rush Sierra sky & dusty ground backdrop
		draw_rect(Rect2(0, 0, size.x, size.y * 0.56), Color(0.42, 0.56, 0.72))
		draw_rect(Rect2(0, size.y * 0.42, size.x, size.y * 0.16), Color(0.88, 0.72, 0.48))
		draw_rect(Rect2(0, size.y * 0.56, size.x, size.y * 0.44), Color(0.58, 0.45, 0.29))

		if _kind == "idle":
			draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.5 - 190, size.y * 0.5), "Choose one of Jim Smiley's famous $5 camp wagers below!", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.98, 0.94, 0.82))
			return

		if _kind == "nag":
			# Race track & finish post
			var fin_x := size.x - 85.0
			draw_line(Vector2(fin_x, size.y * 0.48), Vector2(fin_x, size.y - 12), Color(0.96, 0.88, 0.65), 3.0)
			draw_string(ThemeDB.fallback_font, Vector2(fin_x - 24, size.y * 0.44), "FINISH", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.88, 0.45))
			var p := clampf(_t / 3.6, 0.0, 1.0)
			var gelding_x := lerpf(60.0, fin_x - 16.0, pow(p, 0.82)) if _outcome == "nag" else lerpf(60.0, fin_x + 10.0, pow(p, 0.88))
			var nag_x := lerpf(150.0, fin_x + 4.0, p * 0.55 + pow(p, 3.0) * 0.45) if _outcome == "nag" else lerpf(150.0, fin_x - 34.0, p * 0.80)
			_draw_mini_horse(Vector2(gelding_x, size.y * 0.66), Color(0.32, 0.18, 0.10), p * 18.0, false)
			_draw_mini_horse(Vector2(nag_x, size.y * 0.84), Color(0.56, 0.34, 0.18), p * 22.0, p > 0.50)
			draw_string(ThemeDB.fallback_font, Vector2(18, size.y * 0.68), "Bay Gelding", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.96, 0.92, 0.82))
			draw_string(ThemeDB.fallback_font, Vector2(18, size.y * 0.86), "15-Min Nag", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.88, 0.50))

		elif _kind == "bug":
			var p := clampf(_t / 3.2, 0.0, 1.0)
			# Desert MEXICO border signpost & midway granite boulder
			var mx := size.x - 95.0
			var rock_x := size.x * 0.52
			draw_rect(Rect2(mx, size.y * 0.42, 6, 65), Color(0.38, 0.24, 0.12))
			draw_rect(Rect2(mx - 34, size.y * 0.42, 76, 22), Color(0.86, 0.78, 0.60))
			draw_string(ThemeDB.fallback_font, Vector2(mx - 24, size.y * 0.42 + 16), "MEXICO", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.24, 0.14, 0.08))
			if _outcome == "quit":
				draw_circle(Vector2(rock_x + 12.0, size.y * 0.80), 18.0, Color(0.46, 0.43, 0.39))
			# Scuttling black straddle-bug (either reaches Mexico or ducks under the midway boulder!)
			var bx := lerpf(150.0, mx - 12.0, p) if _outcome == "mexico" else lerpf(150.0, rock_x, minf(1.0, p * 1.75))
			var by := size.y * 0.80 + sin(_t * 14.0) * 2.0
			if _outcome == "mexico" or p < 0.58:
				draw_circle(Vector2(bx, by), 6.0, Color(0.10, 0.10, 0.12))
				for lx in [-6, 0, 6]:
					draw_line(Vector2(bx + lx, by), Vector2(bx + lx - 3, by + 7), Color(0.10, 0.10, 0.12), 1.5)
			# Dogged Jim Smiley marching behind (or halting at the rock!)
			var sx := bx - 68.0
			var sy := size.y * 0.72 - (absf(sin(_t * 10.0)) * 4.0 if (_outcome == "mexico" or p < 0.58) else 0.0)
			draw_rect(Rect2(sx - 8, sy - 14, 16, 24), Color(0.56, 0.18, 0.18))
			draw_circle(Vector2(sx, sy - 22), 7.5, Color(0.92, 0.78, 0.64))
			draw_circle(Vector2(sx, sy - 28), 9.0, Color(0.18, 0.14, 0.12))

		elif _kind == "birds":
			# Split-rail wooden corral fence
			draw_rect(Rect2(80, size.y * 0.64, size.x - 160, 10), Color(0.42, 0.28, 0.15))
			draw_rect(Rect2(80, size.y * 0.80, size.x - 160, 10), Color(0.42, 0.28, 0.15))
			for px in [110, size.x * 0.5, size.x - 110]:
				draw_rect(Rect2(px - 6, size.y * 0.58, 12, 65), Color(0.30, 0.19, 0.10))
			var fly_t := clampf((_t - 1.8) / 1.2, 0.0, 1.0)
			var b1_pos := Vector2(size.x * 0.34, size.y * 0.64 - 11.0 - absf(sin(_t * 4.0)) * 3.0)
			var b2_pos := Vector2(size.x * 0.66, size.y * 0.64 - 11.0 - absf(sin(_t * 4.0 + 1.5)) * 3.0)
			if fly_t > 0.0:
				if _outcome == "left":
					b1_pos += Vector2(-fly_t * 140.0, -fly_t * 130.0)
				else:
					b2_pos += Vector2(fly_t * 140.0, -fly_t * 130.0)
			_draw_mini_bird(b1_pos, Color(0.24, 0.44, 0.72), fly_t > 0.0 and _outcome == "left")
			_draw_mini_bird(b2_pos, Color(0.62, 0.44, 0.26), fly_t > 0.0 and _outcome == "right")
			draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.34 - 28, size.y * 0.94), "Blue Jay", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.95, 0.92, 0.82))
			draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.66 - 26, size.y * 0.94), "Sparrow", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.95, 0.92, 0.82))

	func _draw_mini_horse(pos: Vector2, col: Color, gallop: float, coughing: bool) -> void:
		var bob := absf(sin(gallop)) * 4.0
		var p := pos + Vector2(0, -bob)
		draw_rect(Rect2(p.x - 16, p.y - 10, 32, 14), col)
		draw_circle(p + Vector2(18, -12), 6.5, col)
		draw_line(p + Vector2(-12, 4), p + Vector2(-12 + sin(gallop) * 6.0, 14), col.darkened(0.25), 3.0)
		draw_line(p + Vector2(12, 4), p + Vector2(12 - sin(gallop) * 6.0, 14), col.darkened(0.25), 3.0)
		if coughing:
			draw_circle(p + Vector2(28, -12), 6.0, Color(0.94, 0.92, 0.88, 0.65))
			draw_circle(p + Vector2(-24, 8), 8.0, Color(0.76, 0.62, 0.42, 0.55))

	func _draw_mini_bird(pos: Vector2, col: Color, flying: bool) -> void:
		draw_circle(pos, 9.0, col)
		draw_circle(pos + Vector2(8, -5), 5.5, col.lightened(0.1))
		draw_line(pos + Vector2(13, -5), pos + Vector2(18, -4), Color(0.95, 0.78, 0.22), 2.5)
		if flying:
			var flap := sin(_t * 28.0) * 14.0
			draw_line(pos, pos + Vector2(-10, -10 + flap), col.darkened(0.2), 4.0)
			draw_line(pos, pos + Vector2(6, -12 - flap), col.darkened(0.2), 4.0)

# ---------------- INTERACTIVE FROG-CATCHING MINI-GAME: CLEAR SLUGGISH FROGS, LEAVE THE CHAMPION! ----------------
class _FrogCatchStage extends Control:
	const TARGET_SLUGGISH := 12
	const ROUND_SECONDS := 20.0
	var _active: bool = false
	var _time_left: float = ROUND_SECONDS
	var _sluggish_caught: int = 0
	var _spawn_cd: float = 0.25
	var _champ_pad: int = 5
	var _champ_hop_cd: float = 1.1
	var _t: float = 0.0
	var _pads: Array = []
	var _frogs: Array = [] # Sluggish frogs: {pad_idx, life}
	var _ripples: Array = [] # {pos, age, col, label}
	var _stats_lbl: Label
	var _caption: Label
	var _play_btn: Button
	var _audio: AudioManager

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		_pads = [
			Vector2(0.14, 0.30), Vector2(0.34, 0.24), Vector2(0.56, 0.28), Vector2(0.80, 0.30),
			Vector2(0.18, 0.62), Vector2(0.44, 0.52), Vector2(0.66, 0.58), Vector2(0.86, 0.68),
			Vector2(0.28, 0.84), Vector2(0.54, 0.82), Vector2(0.74, 0.84)
		]

	func reset_idle() -> void:
		_active = false
		_frogs.clear()
		_ripples.clear()
		_champ_pad = 5
		queue_redraw()

	func start_game(stats: Label, cap: Label, btn: Button, aud: AudioManager) -> void:
		_active = true
		_time_left = ROUND_SECONDS
		_sluggish_caught = 0
		_spawn_cd = 0.15
		_champ_pad = 5
		_champ_hop_cd = 1.0
		_frogs.clear()
		_ripples.clear()
		_stats_lbl = stats
		_caption = cap
		_play_btn = btn
		_audio = aud
		_caption.text = "Quick! Scoop all 12 sluggish mud-frogs before they dive—AVOID the darting Golden Champion Jumper (-3s & 1 escapes if you scoop him)!"
		_update_stats()
		queue_redraw()

	func _update_stats() -> void:
		if _stats_lbl:
			var left := maxi(0, TARGET_SLUGGISH - _sluggish_caught)
			_stats_lbl.text = "Sluggish Left: %d  •  Time: %ds" % [left, int(ceilf(_time_left))]

	func _gui_input(event: InputEvent) -> void:
		if not _active:
			return
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var click_p: Vector2 = event.position
			# Check if player accidentally clicked the Golden Champion Jumper!
			var cp := _pad_pos(_champ_pad)
			if click_p.distance_to(cp) <= 32.0:
				_time_left = maxf(0.5, _time_left - 3.0)
				_sluggish_caught = maxi(0, _sluggish_caught - 1)
				if _audio: _audio.play_thud()
				_ripples.append({"pos": cp, "age": 0.0, "col": Color(1.0, 0.38, 0.28), "label": "Leave the best! -3s"})
				_move_champion()
				_update_stats()
				return

			# Check if player scooped a sluggish mud-frog!
			var hit_idx := -1
			for i in range(_frogs.size()):
				var f: Dictionary = _frogs[i]
				var fp := _pad_pos(int(f["pad_idx"]))
				if click_p.distance_to(fp) <= 29.0:
					hit_idx = i
					break
			if hit_idx != -1:
				var caught: Dictionary = _frogs[hit_idx]
				var fp2 := _pad_pos(int(caught["pad_idx"]))
				_frogs.remove_at(hit_idx)
				_sluggish_caught += 1
				GameState.total_frogs_caught += 1
				if _sluggish_caught > GameState.best_frog_catch:
					GameState.best_frog_catch = _sluggish_caught
				GameState.unlock_achievement("pond_first_catch")
				if _audio: _audio.play_croak(0.42)
				_ripples.append({"pos": fp2, "age": 0.0, "col": Color(0.68, 0.96, 0.64), "label": "Scooped!"})
				if _sluggish_caught >= TARGET_SLUGGISH:
					_win_pond_clearing()
				else:
					_update_stats()
			else:
				_ripples.append({"pos": click_p, "age": 0.0, "col": Color(0.70, 0.92, 0.96), "label": "Splash!"})

	func _win_pond_clearing() -> void:
		_active = false
		_frogs.clear()
		_champ_pad = 5
		GameState.pond_cleared_for_champion = true
		GameState.unlock_achievement("pond_master_catcher")
		if _audio: _audio.play_points()
		if _stats_lbl:
			_stats_lbl.text = "✓ Champion Frog Left in Pond!"
		if _play_btn:
			_play_btn.text = "Play Again (20s)"
			_play_btn.visible = true
		if _caption:
			_caption.text = "WELL DONE! You cleared all 12 sluggish mud-frogs out of the pond—leaving ONLY the mighty Golden Champion Jumper waiting in the lily pads for Jim Smiley to catch for you!"

	func _move_champion() -> void:
		var occupied := {}
		for f in _frogs:
			occupied[int(f["pad_idx"])] = true
		var free_pads: Array = []
		for pi in range(_pads.size()):
			if pi != _champ_pad and not occupied.has(pi):
				free_pads.append(pi)
		if not free_pads.is_empty():
			_ripples.append({"pos": _pad_pos(_champ_pad), "age": 0.0, "col": Color(1.0, 0.88, 0.36), "label": ""})
			_champ_pad = int(free_pads[randi() % free_pads.size()])
			_ripples.append({"pos": _pad_pos(_champ_pad), "age": 0.0, "col": Color(1.0, 0.88, 0.36), "label": ""})

	func _pad_pos(idx: int) -> Vector2:
		var n: Vector2 = _pads[idx]
		return Vector2(n.x * size.x, n.y * size.y)

	func _process(delta: float) -> void:
		_t += delta
		var ri := _ripples.size() - 1
		while ri >= 0:
			_ripples[ri]["age"] += delta
			if float(_ripples[ri]["age"]) > 0.80:
				_ripples.remove_at(ri)
			ri -= 1

		if not _active:
			queue_redraw()
			return

		_time_left -= delta
		if _time_left <= 0.0:
			_time_left = 0.0
			_active = false
			_frogs.clear()
			_update_stats()
			if _audio: _audio.play_thud()
			if _play_btn:
				_play_btn.text = "Try Again! (20s)"
				_play_btn.visible = true
			if _caption:
				_caption.text = "Time's up! You scooped %d of %d sluggish frogs—click 'Try Again!' to clear out every slow frog so only the Champion Jumper remains!" % [_sluggish_caught, TARGET_SLUGGISH]
			queue_redraw()
			return

		# Champion hops nimbly between lily pads so you have to watch where you click!
		_champ_hop_cd -= delta
		if _champ_hop_cd <= 0.0:
			_champ_hop_cd = randf_range(0.85, 1.45)
			_move_champion()

		# Expire un-caught sluggish frogs quickly so students stay on their toes!
		var fi := _frogs.size() - 1
		while fi >= 0:
			_frogs[fi]["life"] -= delta
			if float(_frogs[fi]["life"]) <= 0.0:
				_ripples.append({"pos": _pad_pos(int(_frogs[fi]["pad_idx"])), "age": 0.0, "col": Color(0.65, 0.88, 0.90), "label": "Plop!"})
				_frogs.remove_at(fi)
			fi -= 1

		# Spawn sluggish mud-frogs on free pads (faster diving!)
		_spawn_cd -= delta
		var remaining_needed := TARGET_SLUGGISH - _sluggish_caught
		if _spawn_cd <= 0.0 and _frogs.size() < mini(3, remaining_needed):
			_spawn_cd = randf_range(0.35, 0.72)
			var occupied := {_champ_pad: true}
			for f in _frogs:
				occupied[int(f["pad_idx"])] = true
			var free_pads: Array = []
			for pi in range(_pads.size()):
				if not occupied.has(pi):
					free_pads.append(pi)
			if not free_pads.is_empty():
				var chosen := int(free_pads[randi() % free_pads.size()])
				_frogs.append({"pad_idx": chosen, "life": randf_range(1.15, 1.75)})
				_ripples.append({"pos": _pad_pos(chosen), "age": 0.0, "col": Color(0.65, 0.92, 0.85), "label": ""})

		_update_stats()
		queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.33, 0.36))
		# Pine & golden aspen shade corners
		draw_circle(Vector2(28, 24), 78.0, Color(0.08, 0.24, 0.13, 0.85))
		draw_circle(Vector2(size.x - 30, 20), 74.0, Color(0.76, 0.68, 0.22, 0.72))
		draw_circle(Vector2(size.x - 85, 12), 54.0, Color(0.42, 0.56, 0.22, 0.72))
		draw_circle(Vector2(24, size.y - 20), 66.0, Color(0.10, 0.28, 0.15, 0.78))

		# Lily pads & pink blossoms
		for i in range(_pads.size()):
			var pp := _pad_pos(i) + Vector2(sin(_t * 1.2 + float(i)) * 2.5, cos(_t * 1.1 + float(i)) * 1.8)
			draw_circle(pp, 26.0, Color(0.18, 0.48, 0.22))
			draw_circle(pp + Vector2(12, -6), 7.5, Color(0.10, 0.33, 0.36))
			if i % 3 == 0:
				draw_circle(pp + Vector2(-9, -7), 6.5, Color(0.98, 0.84, 0.88))

		# Water ripples & floating feedback labels
		for rp in _ripples:
			var a := float(rp["age"]) / 0.80
			var c: Color = rp["col"]
			draw_arc(rp["pos"], 12.0 + a * 38.0, 0, TAU, 24, Color(c.r, c.g, c.b, (1.0 - a) * 0.75), 2.0)
			var lbl := String(rp["label"])
			if not lbl.is_empty():
				draw_string(ThemeDB.fallback_font, rp["pos"] + Vector2(-34, -18 - a * 24.0), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(c.r, c.g, c.b, 1.0 - a))

		# Always draw the gleaming Golden Champion Jumper (LEAVE HIM IN THE POND!)
		var champ_p := _pad_pos(_champ_pad)
		_draw_pond_frog(champ_p, true, absf(sin(_t * 5.0)) * 7.0)
		draw_string(ThemeDB.fallback_font, champ_p + Vector2(-38, 28), "BEST JUMPER", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.90, 0.42))

		# Draw sluggish mud-frogs (SCOOP THESE!)
		for f in _frogs:
			var fp := _pad_pos(int(f["pad_idx"]))
			_draw_pond_frog(fp, false, absf(sin(_t * 3.0 + float(f["pad_idx"]))) * 2.0)

	func _draw_pond_frog(fp: Vector2, is_champion: bool, hop: float) -> void:
		var body_c := Color(0.92, 0.76, 0.20) if is_champion else Color(0.32, 0.44, 0.24)
		var dark_c := body_c.darkened(0.40)
		var p := fp + Vector2(0, -hop)
		if is_champion:
			draw_arc(fp, 24.0 + sin(_t * 4.0) * 2.5, 0, TAU, 24, Color(1.0, 0.90, 0.42, 0.65), 2.0)
		draw_circle(p + Vector2(-13, 6), 8.5, dark_c)
		draw_circle(p + Vector2(13, 6), 8.5, dark_c)
		draw_circle(p, 14.0, body_c)
		draw_circle(p + Vector2(0, 4), 9.0, Color(0.94, 0.92, 0.62) if is_champion else Color(0.68, 0.70, 0.48))
		draw_circle(p + Vector2(-4, -3), 3.0, dark_c)
		draw_circle(p + Vector2(5, -2), 2.5, dark_c)
		for ex in [-6.5, 6.5]:
			draw_circle(p + Vector2(ex, -12), 5.2, body_c)
			draw_circle(p + Vector2(ex, -12), 3.6, Color(0.98, 0.88, 0.25))
			draw_circle(p + Vector2(ex, -12), 1.8, Color(0.06, 0.06, 0.08))
