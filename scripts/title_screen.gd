extends Control

const WORLD_SCENE := "res://scenes/openworld.tscn"

func _ready() -> void:
	%HowToLabel.hide()
	%PlayButton.pressed.connect(_on_play)
	%HowToButton.pressed.connect(_on_how_to)
	%QuitButton.pressed.connect(get_tree().quit)
	%QuitButton.visible = not OS.has_feature("web")
	%PlayButton.grab_focus()

func _on_play() -> void:
	get_tree().change_scene_to_file(WORLD_SCENE)
	
func _on_how_to() -> void:
	%HowToLabel.visible = not %HowToLabel.visible
