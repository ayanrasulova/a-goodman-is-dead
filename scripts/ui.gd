extends CanvasLayer


var dialogue_balloon_visible : bool = false;
var journal_visible : bool = false;
var selecting_evidence : bool = false;


@onready var transition_animation = $TransitionAnimation


@onready var room_indicator_label: RichTextLabel = $RoomIndicator/RichTextLabel
@onready var room_indicator_animation: AnimationPlayer = $RoomIndicator/AnimationPlayer

@onready var journal: Journal = $Journal

@onready var blackout = $Blackout


@onready var dialogue_open_sound = %DialogueOpenSound
@onready var dialogue_close_sound = %DialogueCloseSound
@onready var journal_open_sound = %JournalOpenSound
@onready var journal_close_sound = %JournalCloseSound

@onready var newspaper = $Newspaper
@onready var advance_prompt = $Newspaper/AdvancePrompt
@onready var final_newspaper = $FinalNewspaper


func _ready():
	DialogueManager.dialogue_started.connect(func(_var):
		dialogue_open_sound.play());
	DialogueManager.dialogue_ended.connect(func(_var):
		dialogue_close_sound.play());
	GameManager.journal_opened.connect(journal_open_sound.play);
	GameManager.journal_closed.connect(journal_close_sound.play);

func start_dialogue(dialogue_filename : String) -> void:
	if dialogue_balloon_visible:
		push_warning("trying to start dialogue " + dialogue_filename + " while dialogue box is already up.");
		return;
	DialogueManager.show_dialogue_balloon_scene("res://scenes/dialogue_balloon/balloon.tscn", load("res://dialogue/" + dialogue_filename + ".dialogue"));
	dialogue_balloon_visible = true;
	pass;

func start_dialogue_at_label(dialogue_filename : String, label : String) -> void:
	if dialogue_balloon_visible:
		push_warning("trying to start dialogue " + dialogue_filename + " at label " + label + " while dialogue box is already up.");
		return;
	DialogueManager.show_dialogue_balloon_scene("res://scenes/dialogue_balloon/balloon.tscn", load("res://dialogue/" + dialogue_filename + ".dialogue"), label);
	dialogue_balloon_visible = true;

func start_dialogue_resource_at_label(resource : DialogueResource, label : String, caller : Node) -> void:
	DialogueManager.show_dialogue_balloon_scene("res://scenes/dialogue_balloon/balloon.tscn", resource, label, [caller]);
	dialogue_balloon_visible = true;

func cover_screen_transition() -> void:
	transition_animation.play("enter");
	await transition_animation.animation_finished;

func uncover_screen_transition() -> void:
	transition_animation.play("leave");
	await transition_animation.animation_finished;

func show_room_indicator(room_name : String) -> void:
	if room_indicator_animation.is_playing(): room_indicator_animation.stop();
	room_indicator_label.text = room_name;
	room_indicator_animation.play("show");
	pass;


func show_journal(page : Journal.Page) -> void:
	if not journal.visible: journal.show();
	journal.show_animation();
	journal_visible = true;
	match page:
		Journal.Page.Suspects: journal.reset_to_suspects_page();
		Journal.Page.Items: journal.reset_to_items_page();
		Journal.Page.Misc: journal.reset_to_misc_page();
	pass;

func hide_journal() -> void:
	journal.hide_animation();
	journal_visible = false;
	pass;


func newspaper_show_and_hide() -> void:
	newspaper.show();
	advance_prompt.hide();
	await get_tree().create_timer(2).timeout;
	advance_prompt.show();
	while not Input.is_action_just_pressed("ui_accept"): await get_tree().process_frame;
	newspaper.hide();
	return;


func show_final_newspaper() -> void:
	var tween = create_tween();
	tween.tween_property(final_newspaper, "modulate:a", 1, 2);
	tween.play();
	pass;
