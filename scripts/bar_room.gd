extends Node2D

@onready var frank = $Frank
@onready var frank_area_2d = $Frank/Area2D

@onready var ollie = $Ollie
@onready var ollie_area_2d = $Ollie/Area2D


func _ready():
	GameManager.entering_bar_room.connect(func():
		if GameManager.has_evidence(Evidence.Enum.GoonNameKnown):
			frank.hide();
			frank_area_2d.monitorable = false;
			frank_area_2d.monitoring = false;
		#condition for ollie appearing in the bar
		
		#condition for gma appearing in the bar
		)
