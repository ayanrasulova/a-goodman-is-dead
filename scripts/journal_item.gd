class_name JournalItem
extends TextureRect

@export var SELECTED_PANEL_COLOR : Color;
@export var UNSELECTED_PANEL_COLOR : Color;

var info_reference : RichTextLabel;
var associated_item : Item;

@onready var panel: Panel = $Panel
@onready var button_prompt: TextureRect = $ButtonPrompt
@onready var exclamation: RichTextLabel = $Exclamation
@onready var check: TextureRect = $Check
@onready var hover_sound = %HoverSound

func _ready() -> void:
	button_prompt.hide();
	panel.modulate = UNSELECTED_PANEL_COLOR;
	focus_entered.connect(_on_focus_entered);
	focus_exited.connect(_on_focus_exited);

func _process(delta):
	offset_transform_scale = lerp(offset_transform_scale, Vector2(1.05, 1.05) if has_focus() else Vector2.ONE, delta * 10);

func _on_focus_entered() -> void:
	hover_sound.play();
	panel.modulate = SELECTED_PANEL_COLOR
	if GameManager.selecting_item and not associated_item.used_up: button_prompt.show();
	if associated_item.new:
		var tween = create_tween();
		tween.tween_interval(0.2);
		tween.tween_property(exclamation, "modulate:a", 0, 0.2);
		tween.play();
		associated_item.new = false;
		GameManager.viewed_new_evidence();
	if info_reference: info_reference.text = associated_item.description;
	pass;

func _on_focus_exited() -> void:
	panel.modulate = UNSELECTED_PANEL_COLOR;
	button_prompt.hide();
	pass;
