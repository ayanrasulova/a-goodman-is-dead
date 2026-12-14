extends Node2D
@onready var kids = $Kids
@onready var kids_area_2d = $Kids/Area2D


func _ready():
	GameManager.entering_outside.connect(func():
		if GameManager.knows_of_ollie:
			kids.show();
			kids_area_2d.monitorable = true;
			kids_area_2d.monitoring = true;
		)
