extends Control
enum Menus {HIDDEN = -1, START_MENU = 0, SETTINGS_MENU}
var active_menu = 0
@onready var mouse_sensitivity_slider: HSlider = $SettingsMenu/TabContainer/Controls/VBoxContainer/MouseSensitivitySlider
@onready var input_map: GridContainer = $SettingsMenu/TabContainer/Controls/VBoxContainer/InputMap


func _ready():
	show()
	active_menu = Menus.START_MENU
	update_menu()

func _on_resume_pressed() -> void:
	hide()
	get_tree().paused = false

func _on_settings_pressed() -> void:
	active_menu = Menus.SETTINGS_MENU
	init_controls()
	update_menu()

func _on_quit_pressed() -> void:
	if multiplayer.is_server():
		multiplayer.get_multiplayer_peer().close()
	get_tree().quit()

func update_menu() -> void:
	for child in get_children(true):
		child.visible = false
	if active_menu == -1:
		hide()
		return
	get_child(active_menu).visible = true

func back_to_main():
	active_menu = Menus.START_MENU
	for child in get_children(true):
		child.visible = false
	update_menu()

func close_menu():
	active_menu = Menus.HIDDEN
	update_menu()

func _on_master_volume_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(0, value)
	if value <= -49.0:
		if !AudioServer.is_bus_mute(0):
			AudioServer.set_bus_mute(0,true)
	elif AudioServer.is_bus_mute(0):
		AudioServer.set_bus_mute(0,false)


func _on_sfx_volume_slider_value_changed(value: float) -> void:
	var bus = AudioServer.get_bus_index('SFX')
	AudioServer.set_bus_volume_db(bus, value)
	if value <= -49.0:
		if !AudioServer.is_bus_mute(bus):
			AudioServer.set_bus_mute(bus,true)
	elif AudioServer.is_bus_mute(bus):
		AudioServer.set_bus_mute(bus,false)


func _on_mouse_sensitivity_slider_value_changed(value: float) -> void:
	global.mouse_sensitivity = value

func init_controls(): # Controls set up
	mouse_sensitivity_slider.value = global.mouse_sensitivity
	for child in input_map.get_children():
		if child is LineEdit:
			var events = InputMap.action_get_events(child.name)
			if len(events) == 0: continue
			child.text = events[0].as_text().split('(')[0]
			
			# Bind signals
			child.focus_entered.connect(_on_control_focus_entered)
			child.gui_input.connect(_on_control_gui_input)


func _on_control_gui_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var input_field = get_viewport().gui_get_focus_owner()
		input_field.text = event.as_text_key_label()
		input_field.release_focus()
		InputMap.action_erase_events(input_field.name)
		InputMap.action_add_event(input_field.name, event)


func _on_control_focus_entered() -> void:
	var text_field : LineEdit = get_viewport().gui_get_focus_owner()
	text_field.text = 'Waiting...'

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("Forward"):
		print('forward')
