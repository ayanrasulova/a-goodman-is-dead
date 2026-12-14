extends Node2D
@onready var grandma = $Grandma
@onready var grandma_area_2d = $Grandma/Area2D

@onready var ollie = $Ollie
@onready var ollie_area_2d = $Ollie/Area2D

func _ready():
	GameManager.entering_grandma_room.connect(func():
		if GameManager.has_evidence(Evidence.Enum.GageKnowsAffair) and GameManager.veronica_affair_revealed and GameManager.grandma_gun_connection_done:
			grandma.hide();
			grandma_area_2d.monitorable = false;
			grandma_area_2d.monitoring = false;
		if GameManager.all_suspects_clear():
			ollie.hide();
			ollie_area_2d.monitorable = false;
			ollie_area_2d.monitoring = false;
		
		)
