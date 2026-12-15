extends Control
@onready var begin = $TextureRect/VBoxContainer/Begin
@onready var quit = $TextureRect/VBoxContainer/Quit
var pressed : bool = false;

func _ready():
	begin.pressed.connect(func(): 
		if pressed: return;
		pressed = true;
		await UI.cover_screen_transition();
		GameManager.start_game();
		UI.uncover_screen_transition();)
	quit.pressed.connect(func():
		if pressed: return;
		pressed = true;
		get_tree().quit());
	
	begin.grab_focus();
	
	
