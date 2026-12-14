extends Button
@onready var prompt: TextureRect = $Prompt

func _ready() -> void:
	focus_entered.connect(prompt.show)
	focus_exited.connect(prompt.hide)
