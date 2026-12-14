extends Node

## This file is intended to contain all the significant truth conditions
## relevant for dialogue in the game
#
## dictionary of relevant truth statements
#static var dialogue_conditions = {
	#"jacket_found":false, "letter_found":false, "casings_found":false, # Evidence found at crime scene
	#
	#}
#
## these are all self explanatory
#func set_true(condition: String):
	#dialogue_conditions[condition] = true
	#
#func set_false(condition: String):
	#dialogue_conditions[condition] = false
#
#func get_condition(condition: String):
	#return dialogue_conditions[condition]

# ============= OUTSIDE ==============
var super_intro: bool = false;
# ============= ROOM 10 ==============
var asked_motive: bool = false;
var asked_method: bool = false;
var asked_grandma: bool = false;	
var frank_in_bar: bool = true;


# ============= ROOM 11 ==============
var jacket_found: bool = false
var letter_found: bool = false
var casings_found: bool = false

# ============= ROOM 20 ==============
var affair_known: bool = false
var met_Veronica: bool = false

# ============= ROOM 21 ==============
var frank_has_associate: bool = false
# ============= ROOM 30 ==============
# ============= ROOM 31 ==============
var knows_businessman: bool = false
