extends Control

const WORLD_SCENE := "res://scenes/openworld.tscn"
const TITLE_SCENE := "res://scenes/title_screen.tscn"

func _ready() -> void:
	var total := GameState.results.size()
	var survivors := 0
	var elder_lines: PackedStringArray = []
	var skills: PackedStringArray = []
	
	for result in GameState.results:
		if result["alive"]:
			survivors += 1
			elder_lines.append("%s lived to see the snow." % result["name"])
		else:
			elder_lines.append("%s is gone." % result["name"])
		if result["skill"] != "":
			skills.append(result["skill"])
			
	%TitleLabel.text = "%d of %d elders survived" % [survivors, total]
	%StoryLabel.text = _get_story(survivors, total)
	%ElderList.text = "\n".join(elder_lines)
	if skills.is_empty():
		%SkillsLabel.text = "You learned nothing from the old ones."
	else:
		%SkillsLabel.text = "They taught you: " + ", ".join(skills)
	%EpilogueLabel.text = "Many winters later, you are the old one by the fire.\nAt dawn, a young one picks up the basket."

	%PlayAgainButton.pressed.connect(_on_play_again)
	%MenuButton.pressed.connect(_on_menu)
	%PlayAgainButton.grab_focus()

func _get_story(survivors: int, total: int) -> String:
	if survivors == total:
		return "Every elder lived to see the snow. The fire burns warm tonight."
	if survivors == 0:
		return "The village has fallen quiet. Only you remain."
	if survivors >= total / 2.0:
		return "Some of the old ones are gone. But their stories live on in you."
	return "Few are left by the fire. The winter will be long."
	
func _on_play_again() -> void:
	get_tree().change_scene_to_file(WORLD_SCENE)
	
func _on_menu() -> void:
	get_tree().change_scene_to_file(TITLE_SCENE)
