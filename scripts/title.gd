extends Control
@onready var begin = $TextureRect/VBoxContainer/Begin
@onready var quit = $TextureRect/VBoxContainer/Quit


func _ready():
	begin.pressed.connect(func(): 
		await UI.cover_screen_transition();
		GameManager.start_game();
		UI.uncover_screen_transition();)
	quit.pressed.connect(func():
		get_tree().quit());
	
	begin.grab_focus();
	
	
