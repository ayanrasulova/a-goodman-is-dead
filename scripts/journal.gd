class_name Journal
extends Control

const JOURNAL_EVIDENCE_ITEM = preload("uid://cm1itas2dmo8k")
const JOURNAL_ITEM = preload("uid://cir5h4q722nww")


enum BumperButtonPrompts {
		Left,
		Right,
		Both
}

enum Page {
	Suspects,
	SuspectNotes,
	Items,
	Misc
}

@export var page_turn_sounds : Array[AudioStream];

var current_page : Page = Page.Suspects;

@onready var lb_prompt: TextureRect = $TextureRect/LBPrompt
@onready var lb_exclamation: RichTextLabel = $TextureRect/LBPrompt/Notification
@onready var rb_prompt: TextureRect = $TextureRect/RBPrompt
@onready var rb_exclamation: RichTextLabel = $TextureRect/RBPrompt/Notification


@onready var misc: Control = $TextureRect/Misc
@onready var misc_container: VBoxContainer = $TextureRect/Misc/VBoxContainer
@onready var misc_container_2: VBoxContainer = $TextureRect/Misc/VBoxContainer2



@onready var items: Control = $TextureRect/Items
@onready var items_container: GridContainer = $TextureRect/Items/ItemsContainer;
@onready var info: RichTextLabel = $TextureRect/Items/Info


@onready var suspects: Control = $TextureRect/Suspects
var viewing_suspect_notes : bool = false;
var currently_viewed_portrait : JournalPortrait;
@onready var portraits: Control = $TextureRect/Suspects/Portraits
@onready var make_select_text: RichTextLabel = $TextureRect/Suspects/Notes/SelectText
@onready var no_evidence_text: RichTextLabel = $TextureRect/Suspects/Notes/NoEvidenceText
@onready var suspect_name_text: RichTextLabel = $TextureRect/Suspects/Notes/SuspectNameText
@onready var cleared_text = $TextureRect/Suspects/Notes/ClearedText
@onready var exit_button_prompt: TextureRect = $TextureRect/Suspects/Notes/ExitPrompt
@onready var evidence_list: VBoxContainer = $TextureRect/Suspects/Notes/EvidenceList

@onready var present_text : RichTextLabel = $PresentText
@onready var present_text_animation_player : AnimationPlayer = $PresentText/AnimationPlayer

@onready var animation_player = $TextureRect/AnimationPlayer
@onready var journal_page_turn_sound = %JournalPageTurnSound


func hide_animation() -> void:
	animation_player.play_backwards("appear");
	present_text_animation_player.play("RESET");

func show_animation() -> void:
	animation_player.play("appear");
	#when the journal opens
	#populate the items grid
	for item in items_container.get_children():
		items_container.remove_child(item);
		item.queue_free();

	for item : Item in GameManager.get_collected_items():
		var spawn : JournalItem = JOURNAL_ITEM.instantiate();
		spawn.associated_item = item;
		spawn.info_reference = info;
		items_container.add_child(spawn);
		spawn.texture = item.texture;
		if not item.new:
			spawn.exclamation.hide();
		if item.used_up: spawn.check.show();
		else: spawn.check.hide();
	
	if GameManager.selecting_evidence:
		present_text.text = "[wave]select evidence to present...";
		present_text_animation_player.play("appear");
	elif GameManager.selecting_item:
		present_text.text = "[wave]select an item to present...";
		present_text_animation_player.play("appear");

func _ready() -> void:
	viewing_suspect_notes = false;
	hide();
	get_viewport().gui_focus_changed.connect(func(node):
		if not node is JournalPortrait: return;
		var portrait : JournalPortrait = node as JournalPortrait;
		if GameManager.suspect_states[portrait.suspect] == GameTypes.SuspectState.Undiscovered: suspect_name_text.text = "???"
		else: suspect_name_text.text = GameTypes.SUSPECT_NAMES[portrait.suspect];
		if GameManager.suspect_states[portrait.suspect] == GameTypes.SuspectState.Cleared: cleared_text.show();
		else: cleared_text.hide();
		)


func _unhandled_input(event: InputEvent) -> void:
	if GameManager.current_state != GameManager.State.InGame: return;
	if not UI.dialogue_balloon_visible and not UI.journal_visible and not GameManager.in_room_transition:
		if event.is_action_pressed("ui_cancel"):
			GameManager.browse_evidence();
			return;
	if not UI.journal_visible: 
		get_viewport().set_input_as_handled();
		return;

	match current_page:
		Page.Suspects:
			#selection logic comes first
			if GameManager.selecting_evidence:
				if event.is_action_pressed("ui_accept"):
					#selecting a suspect and going into the evidence browsing
					viewing_suspect_notes = true;
					var selected_portrait : JournalPortrait = get_viewport().gui_get_focus_owner() as JournalPortrait;
					if not selected_portrait:
						push_error("something went wrong");
						return;
					var selected_suspect : GameTypes.Suspects = selected_portrait.suspect;
					populate_suspect_notes_list(selected_suspect);
					currently_viewed_portrait = selected_portrait;
					return;
				elif event.is_action_pressed("ui_cancel"):
					# exit journal browsing prematurely
					GameManager.exit_selecting_evidence();
					pass;
				elif event.is_action_pressed("ui_page_down"):
					#moving to misc page (when selecting evidence we skip the items page)
					reset_to_misc_page();
					play_page_turn_sound();
				return;
			
			#normal logic
			if event.is_action_pressed("ui_cancel"):
				#closing journal
				GameManager.finish_browsing_evidence();
				pass;
			elif event.is_action_pressed("ui_accept"):
				#selecting a suspect and going into the evidence browsing
				viewing_suspect_notes = true;
				var selected_portrait : JournalPortrait = get_viewport().gui_get_focus_owner() as JournalPortrait;
				if not selected_portrait:
					push_error("something went wrong");
					return;
				var selected_suspect : GameTypes.Suspects = selected_portrait.suspect;
				populate_suspect_notes_list(selected_suspect);
				currently_viewed_portrait = selected_portrait;
			elif event.is_action_pressed("ui_page_down"):
				#moving to items page
				reset_to_items_page();
				play_page_turn_sound();
			pass;
		Page.SuspectNotes:
			if GameManager.selecting_evidence:
				if event.is_action_pressed("ui_accept"):
					#select this piece of focused evidence
					var focused : JournalEvidenceItem = get_viewport().gui_get_focus_owner() as JournalEvidenceItem;
					GameManager.selected_evidence = GameManager.all_evidence.find_key(focused.associated_evidence);
					if GameManager.selected_evidence == null:
						push_error("Something has gone wrong with evidence selection.");
					GameManager.finish_selecting_evidence();
					return;
			
			if event.is_action_pressed("ui_cancel"):
				#leaving suspect evidence selection
				exit_button_prompt.hide();
				make_select_text.show();
				for child in evidence_list.get_children():
					child.queue_free();
				await get_tree().process_frame;
				set_portraits_focusable();
				currently_viewed_portrait.grab_focus();
				currently_viewed_portrait.selected = false;
				current_page = Page.Suspects;
			elif event.is_action_pressed("ui_page_down"):
				#if we're selecting evidence we go to misc evidence instead
				if GameManager.selecting_evidence:
					reset_to_misc_page();
					play_page_turn_sound();
					return;
				#moving to items page
				reset_to_items_page();
				play_page_turn_sound();
			pass;
		Page.Items:
			if GameManager.selecting_item:
				# exit journal browsing prematurely
				if event.is_action_pressed("ui_cancel"):
					GameManager.exit_selecting_evidence();
					pass;
				if event.is_action_pressed("ui_accept"):
					#select the item we're focused on
					var focused : JournalItem = get_viewport().gui_get_focus_owner() as JournalItem;
					if focused.associated_item.used_up: return;
					GameManager.selected_item = GameManager.all_items.find_key(focused.associated_item);
					if GameManager.selected_item == null:
						push_error("Something went wrong with item selection.");
					GameManager.finish_selecting_item();
				return;

			
			if event.is_action_pressed("ui_page_up"):
				#move to suspects page
				reset_to_suspects_page();
				play_page_turn_sound();
			elif event.is_action_pressed("ui_page_down"):
				#move to misc page
				reset_to_misc_page();
				play_page_turn_sound();
			elif event.is_action_pressed("ui_cancel"):
				#close the journal
				GameManager.finish_browsing_evidence();
			pass;
		Page.Misc:
			if GameManager.selecting_evidence:
				#different input logic for selecting evidence
				if event.is_action_pressed("ui_page_up"):
					#move to suspects page
					reset_to_suspects_page();
					play_page_turn_sound();
				elif event.is_action_pressed("ui_accept"):
					#select this piece of focused evidence
					var focused : JournalEvidenceItem = get_viewport().gui_get_focus_owner() as JournalEvidenceItem;
					GameManager.selected_evidence = GameManager.all_evidence.find_key(focused.associated_evidence);
					if GameManager.selected_evidence == null:
						push_error("Something has gone wrong with evidence selection.");
					GameManager.finish_selecting_evidence();
					return;
				return;
			
			if event.is_action_pressed("ui_page_up"):
				#move to items page
				reset_to_items_page();
				play_page_turn_sound();
			if event.is_action_pressed("ui_cancel"):
				#close the journal
				GameManager.finish_browsing_evidence();
			pass;


func reset_to_misc_page() -> void:
	items.hide();
	suspects.hide();
	misc.show();
	current_page = Page.Misc;
	set_bumper_button_prompts(BumperButtonPrompts.Left);
	rb_exclamation.hide();
	if GameManager.any_unviewed_new_items() or GameManager.any_unviewed_new_suspect_evidence(): lb_exclamation.show();
	else: lb_exclamation.hide();
	for child in misc_container.get_children():
		misc_container.remove_child(child);
		child.queue_free();
	for child in misc_container_2.get_children():
		misc_container_2.remove_child(child);
		child.queue_free();

	var misc_evidence : Array[Evidence] = GameManager.get_collected_evidence().filter(func(e : Evidence): return e.associated_suspect == GameTypes.Suspects.None);
	for ev in misc_evidence:
		var spawn : JournalEvidenceItem = JOURNAL_EVIDENCE_ITEM.instantiate();
		spawn.associated_evidence = ev;
		misc_container.add_child(spawn);
		spawn.text = ev.evidence_string_description;
		if not ev.new: spawn.exclamation.hide();

	if misc_container.get_child_count() > 0:
		misc_container.get_child(0).grab_focus();
	
func reset_to_suspects_page() -> void:
	misc.hide();
	items.hide();
	suspects.show();
	current_page = Page.Suspects;
	for child in portraits.get_children():
		child.selected = false;
	for child in evidence_list.get_children():
		child.queue_free();
	if viewing_suspect_notes and currently_viewed_portrait:
		currently_viewed_portrait.unselect();
	exit_button_prompt.hide();
	make_select_text.show();
	set_portraits_focusable();
	suspect_name_text.show();
	set_bumper_button_prompts(BumperButtonPrompts.Right);
	if GameManager.any_unviewed_new_items() or GameManager.any_unviewed_new_misc_evidence():
		rb_exclamation.show();
	else: rb_exclamation.hide();
	lb_exclamation.hide();
	portraits.get_children()[0].grab_focus();
	pass;

func reset_to_items_page() -> void:
	suspects.hide();
	misc.hide();
	items.show();
	set_bumper_button_prompts(BumperButtonPrompts.Both);
	if GameManager.any_unviewed_new_suspect_evidence(): lb_exclamation.show();
	else: lb_exclamation.hide();
	if GameManager.any_unviewed_new_misc_evidence(): rb_exclamation.show();
	else: rb_exclamation.hide();
	current_page = Page.Items;
	if items_container.get_child_count() > 0:
		items_container.get_child(0).grab_focus();
	else:
		info.text = "you haven't collected any items yet.";
	pass;

func populate_suspect_notes_list(suspect : GameTypes.Suspects) -> void:
	var filtered_evidence : Array[Evidence];
	filtered_evidence = GameManager.get_collected_evidence().filter(func(e : Evidence): return e.associated_suspect == suspect );
	
	for child in evidence_list.get_children():
		evidence_list.remove_child(child);
		child.queue_free();
	
	for evidence in filtered_evidence:
		var new_list_element : JournalEvidenceItem = JOURNAL_EVIDENCE_ITEM.instantiate();
		new_list_element.text = evidence.evidence_string_description;
		new_list_element.associated_evidence = evidence;
		evidence_list.add_child(new_list_element);
		if not evidence.new : new_list_element.exclamation.hide();

	if evidence_list.get_child_count() > 0:
		#we successfully selected a portrait of a suspect that we have evidence on
		var first : JournalEvidenceItem = evidence_list.get_child(0) as JournalEvidenceItem;
		var selected_portrait : JournalPortrait = get_viewport().gui_get_focus_owner() as JournalPortrait;
		selected_portrait.selected = true;
		make_select_text.hide();
		exit_button_prompt.show();
		set_portraits_unfocusable();
		first.grab_focus();
		current_page = Page.SuspectNotes;
		suspect_name_text.text = GameTypes.SUSPECT_NAMES[suspect];
		suspect_name_text.show();
	else:
		#no evidence for this suspect, yet
		var tween = create_tween();
		tween.tween_property(no_evidence_text, "modulate:a", 1, 0.2);
		tween.tween_interval(0.5);
		tween.tween_property(no_evidence_text, "modulate:a", 0, 0.2);
		tween.set_parallel(false);
		tween.play();


func set_portraits_unfocusable() -> void:
	for portrait in portraits.get_children():
		portrait = portrait as JournalPortrait;
		portrait.focus_mode = Control.FOCUS_NONE;

func set_portraits_focusable() -> void:
	for portrait in portraits.get_children():
		portrait = portrait as JournalPortrait;
		portrait.focus_mode = Control.FOCUS_ALL;

func set_bumper_button_prompts(value : BumperButtonPrompts) -> void:
	if GameManager.selecting_item:
		lb_prompt.modulate.a = 0;
		rb_prompt.modulate.a = 0;
		return;
	
	match value:
		BumperButtonPrompts.Left:
			lb_prompt.modulate.a = 1;
			rb_prompt.modulate.a = 0.1;
		BumperButtonPrompts.Right:
			lb_prompt.modulate.a = 0.1;
			rb_prompt.modulate.a = 1;
		BumperButtonPrompts.Both:
			lb_prompt.modulate.a = 1;
			rb_prompt.modulate.a = 1;

func play_page_turn_sound() -> void:
	var choose = page_turn_sounds.pick_random();
	while choose == journal_page_turn_sound.stream: choose = page_turn_sounds.pick_random();
	journal_page_turn_sound.stream = choose;
	journal_page_turn_sound.play();
