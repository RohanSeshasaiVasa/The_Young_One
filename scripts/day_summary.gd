class_name DaySummary
extends CanvasLayer

@onready var title_label: Label = %TitleLabel
@onready var info_label: Label = %InfoLabel
@onready var next_button: Button = %NextButton

func _ready() -> void:
	hide()
	next_button.pressed.connect(_on_next_pressed)
	
func open() -> void:
	title_label.text = "Night falls on day %d" % GameState.day

	var lines: PackedStringArray = []
	lines.append("Food brought home today: %d" % GameState.stored_today)
	if GameState.lost_today > 0:
		lines.append("Lost in the dark: %d" % GameState.lost_today)

	lines.append("")
	lines.append("The tribe:")
	for node in get_tree().get_nodes_in_group("elders"):
		var report: String = (node as Elder).get_night_report()
		if report != "":
			lines.append("  " + report)

	lines.append("")
	if not GameState.spoiled_today.is_empty():
		lines.append("Spoiled overnight: " + GameState.describe(GameState.spoiled_today))
	lines.append("Village store: %d" % GameState.store.size())
	if not GameState.store.is_empty():
		lines.append("  " + GameState.describe(GameState.store))
	var at_risk := GameState.spoiling_next()
	if not at_risk.is_empty():
		lines.append("Will spoil tomorrow night: " + GameState.describe(at_risk))

	info_label.text = "\n".join(lines)   # ← everything above must come BEFORE this line

	next_button.text = "Finish" if GameState.is_last_day() else "Sleep until dawn"
	show()
	next_button.grab_focus()
	
func _on_next_pressed() -> void:
	hide()
	if GameState.is_last_day():
		GameState.reset()
		get_tree().paused = false
		get_tree().reload_current_scene()
	else:
		GameState.start_next_day()
