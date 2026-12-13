extends Control
@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	GameManager.suspect_identified.connect(func(): animation_player.play("reveal"));
