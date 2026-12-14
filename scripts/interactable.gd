class_name Interactable
extends Area2D

## The [DialogueResource] to use when starting dialogue.
@export var dialogue_resource: DialogueResource = null:
	set(value):
		dialogue_resource = value
		if dialogue_resource == null:
			dialogue_cue = ""
		notify_property_list_changed()
	get:
		return dialogue_resource

## The target cue to start dialogue from.
@export var dialogue_cue: String = ""

## If this interactable's dialogue will change the room, it'll go here
@export var room_transition : RoomPoint.RoomPoints = RoomPoint.RoomPoints.OutsideSpawn;

## If this interactable's dialogue has multiple rooms to change to, it'll reference this array
@export var room_transitions : Array[RoomPoint.RoomPoints] = [RoomPoint.RoomPoints.OutsideSpawn];

@export var sprite_to_outline : Node2D = null;
var outline_on : bool = false;
@export var outline_color : Color = Color.WHITE;
var current_outline_color : Color;

func set_outline(value : bool) -> void:
	if not sprite_to_outline: return;
	var shader : ShaderMaterial = sprite_to_outline.material as ShaderMaterial;
	if not shader: return;
	outline_on = value;

func _ready() -> void:
	current_outline_color.a = 0.0;
	

func _process(delta: float) -> void:
	current_outline_color.r = outline_color.r;
	current_outline_color.g = outline_color.g;
	current_outline_color.b = outline_color.b;
	current_outline_color.a = lerp(current_outline_color.a, 0.2 if outline_on and not UI.dialogue_balloon_visible else 0.0, delta * 10);
	if sprite_to_outline:
		var shader : ShaderMaterial = sprite_to_outline.material as ShaderMaterial;
		shader.set_shader_parameter("clr", current_outline_color);

func interact() -> void:
	UI.start_dialogue_resource_at_label(dialogue_resource, dialogue_cue, self);

func go_to_room() -> void:
	GameManager.go_to_room(room_transition);

func go_to_room_index(index : int) -> void:
	GameManager.go_to_room(room_transitions[index]);
