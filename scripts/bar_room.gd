extends Node2D

@onready var frank = $Frank
@onready var frank_area_2d = $Frank/Area2D

@onready var ollie = $Ollie
@onready var ollie_area_2d = $Ollie/Area2D

@onready var grandma = $Grandma
@onready var grandma_area_2d = $Grandma/Area2D



func _ready():
	GameManager.entering_bar_room.connect(func():
		if GameManager.has_evidence(Evidence.Enum.GoonNameKnown):
			frank.hide();
			frank_area_2d.monitorable = false;
			frank_area_2d.monitoring = false;
			DialogueConditions.frank_in_bar = false;
			
		#condition for ollie appearing in the bar
		if GameManager.all_suspects_clear():
			ollie.show();
			ollie_area_2d.monitorable = true;
			ollie_area_2d.monitoring = true;
			grandma.hide();
			grandma_area_2d.monitorable = false;
			grandma_area_2d.monitoring = false;
		
		#condition for gma appearing in the bar
		if GameManager.has_evidence(Evidence.Enum.GageKnowsAffair) and GameManager.veronica_affair_revealed and GameManager.grandma_gun_connection_done:
			grandma.show();
			grandma_area_2d.monitorable = true;
			grandma_area_2d.monitoring = true;
		)
