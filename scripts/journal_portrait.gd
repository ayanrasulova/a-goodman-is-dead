class_name JournalPortrait
extends TextureRect

@export var suspect : GameTypes.Suspects;

const EVIDENCE_BUTTON = preload("uid://dqe42de2hmk2o")
const SELECT_BUTTON = preload("uid://csp8vf64g71dv")
const UNKNOWN_TEXTURE = preload("uid://c6y664n2m725j")


@onready var panel: Panel = $Panel
@onready var select_prompt: TextureRect = $SelectPrompt
@onready var exclamation: RichTextLabel = $Exclamation
@onready var hover_sound = %HoverSound
@onready var cleared_checkmark = $ClearedCheckmark

var selected : bool = false;
@onready var default_portrait_texture = texture;
@onready var rot_dir : int = -1 if randi_range(0, 1) < 0 else 1;
@onready var rotation_amount : float = randf_range(0, 0.1);

func _ready() -> void:
	panel.hide();
	select_prompt.hide();
	z_index = 1;
	
	GameManager.new_evidence_viewed.connect(_see_to_remove_exclamation);
	GameManager.journal_opened.connect(func():
		select_prompt.texture = EVIDENCE_BUTTON if GameManager.selecting_evidence else SELECT_BUTTON;
		match GameManager.suspect_states[suspect]:
			GameTypes.SuspectState.Undiscovered:
				texture = UNKNOWN_TEXTURE;
				cleared_checkmark.hide();
			GameTypes.SuspectState.Known:
				texture = default_portrait_texture;
				cleared_checkmark.hide();
			GameTypes.SuspectState.Cleared:
				texture = default_portrait_texture;
				cleared_checkmark.show();
		_see_to_remove_exclamation(););
	focus_entered.connect(func():
		hover_sound.play();
		z_index = 3;
		panel.show()
		select_prompt.show());
	focus_exited.connect(func():
		if selected :
			select_prompt.hide();
			return;
		z_index = 1;
		panel.hide()
		select_prompt.hide());

func _process(delta):
	offset_transform_scale = lerp(offset_transform_scale, Vector2(1.05, 1.05) if has_focus() else Vector2.ONE, delta * 10);
	offset_transform_rotation = lerp(offset_transform_rotation, float(rotation_amount) * rot_dir if has_focus() else 0.0, delta * 10);

func unselect() -> void:
	panel.hide();
	z_index = 1;
	select_prompt.hide();

func _see_to_remove_exclamation() -> void:
	var related_collected_evidence : Array[Evidence] = GameManager.get_collected_evidence().filter(func(e : Evidence):return e.associated_suspect == suspect);
	related_collected_evidence = related_collected_evidence.filter(func(e : Evidence): return e.new);
	if not related_collected_evidence.is_empty(): exclamation.show();
	else: exclamation.hide();
