extends Node
var player : Player;

const TITLE = preload("uid://bivy3kpbq5usq")
const WORLD = preload("uid://n6x4r0tncpp3")

enum State {
	Title,
	InGame
}

@export_category("Debug/Progress")
@export var start_in_game : bool = true;
@export var starting_room_point : RoomPoint.RoomPoints = RoomPoint.RoomPoints.OutsideSpawn;
@export var do_start_sequence : bool = false;
@export var veronica_affair_revealed : bool = false;
@export var grandma_gun_connection_done : bool = false;
@export var knows_of_ollie : bool = false;
@export var gotten_veronica_hint : bool = false;
@export var gotten_bar_hint : bool = false;
var current_state : State;

@export_category("Evidence")
@export var all_items : Dictionary[GameTypes.Items, Item];
@export var collected_items : Dictionary[GameTypes.Items, bool];

@export var collected_evidence : Dictionary[Evidence.Enum, bool];
@export var all_evidence: Dictionary[Evidence.Enum, Evidence];

@export var suspect_states : Dictionary[GameTypes.Suspects, GameTypes.SuspectState];

#for city ambiance sound
@onready var city_ambiance_bus: int = AudioServer.get_bus_index("City Ambiance")
@onready var city_ambiance_lowpass: AudioEffectLowPassFilter = AudioServer.get_bus_effect(city_ambiance_bus, 0)

var room_locations : Dictionary[RoomPoint.RoomPoints, Vector2] = {};
var last_room_point : RoomPoint.RoomPoints = RoomPoint.RoomPoints.OutsideSpawn;
var in_room_transition : bool = false;
signal entering_bar_room;
signal entering_grandma_room;
signal entering_outside;

signal item_collected(item : GameTypes.Items);
signal evidence_collected;
signal journal_opened;
signal journal_closed;
signal new_evidence_viewed;
signal suspect_identified;
signal suspect_cleared;
var selecting_evidence : bool = false;
var selecting_item : bool = false;
var exit_early : bool = false;

var selected_item : GameTypes.Items;
var selected_evidence : Evidence.Enum;

@onready var evidence_found_sound = %EvidenceFoundSound
@onready var suspect_identified_sound = %SuspectIdentifiedSound
@onready var suspect_cleared_sound = %SuspectClearedSound

@onready var trash_sound = %TrashSound
@onready var fall_out_of_dumpster_sound = %FallOutOfDumpsterSound
@onready var ollie_hit_sound = %OllieHitSound

@onready var door_open_sound = %DoorOpenSound
@onready var elevator_sound = %ElevatorSound



func viewed_new_evidence() -> void:
	new_evidence_viewed.emit();

func _ready() -> void:
	await get_tree().root.ready;
	if not start_in_game:
		#start on title screen
		get_tree().change_scene_to_packed(TITLE);
		current_state = State.Title;
		return;
	else:
		#start in game
		start_game()
	
	DialogueManager.dialogue_ended.connect(check_if_only_veronica_isnt_clear);
	DialogueManager.dialogue_ended.connect(func(_resc):
		if not all_suspects_clear(): return;
		if gotten_bar_hint: return;
		while UI.dialogue_balloon_visible: await get_tree().process_frame;
		UI.start_dialogue_at_label("room10", "suspects_all_crossed")
		)

func start_game() -> void:
	get_tree().change_scene_to_packed(WORLD)
	await get_tree().process_frame  # scene gets swapped in
	await get_tree().process_frame  # new scene's _ready has run
	world_setup()
	current_state = State.InGame;

func world_setup() -> void:
	#get a ref to the player
	player = get_tree().get_first_node_in_group("Player") as Player;
	
	evidence_collected.connect(func(): evidence_found_sound.play());
	
	#store a dictionary of room points that the player can teleport to
	var room_points = get_tree().get_nodes_in_group("RoomPoint");
	for point in room_points:
		var rp := point as RoomPoint;
		room_locations[rp.location_index] = rp.global_position;
	
	teleport_player_to_room_point(starting_room_point)
	MusicManager.play_track(&"floor1")
	
	if do_start_sequence:
		start_sequence();

func start_sequence() -> void:
	UI.blackout.show();
	UI.start_dialogue_resource_at_label(preload("res://dialogue/outside.dialogue"), "wake_up", self);
	await DialogueManager.dialogue_ended
	await UI.newspaper_show_and_hide();
	UI.blackout.hide();
	UI.start_dialogue_resource_at_label(preload("res://dialogue/outside.dialogue"), "short_tutorial", self);
	pass;

func met_suspect(suspect : GameTypes.Suspects) -> bool:
	return suspect_states[suspect] != GameTypes.SuspectState.Undiscovered;

func identify_suspect(suspect : GameTypes.Suspects) -> void:
	if suspect_states[suspect] != GameTypes.SuspectState.Undiscovered: return;
	suspect_states[suspect] = GameTypes.SuspectState.Known;
	suspect_identified.emit();
	suspect_identified_sound.play();

func clear_suspect(suspect : GameTypes.Suspects) -> void:
	if suspect_states[suspect] != GameTypes.SuspectState.Known: return;
	suspect_states[suspect] = GameTypes.SuspectState.Cleared;
	suspect_cleared.emit();
	suspect_cleared_sound.play();
	
	

func is_suspect_clear(suspect : GameTypes.Suspects) -> bool:
	return suspect_states[suspect] == GameTypes.SuspectState.Cleared;

func only_veronica_sus() -> bool:
	if suspect_states[GameTypes.Suspects.Fatale] != GameTypes.SuspectState.Known: return false;
	for k : GameTypes.Suspects in suspect_states.keys():
		if k == GameTypes.Suspects.Fatale: continue;
		if suspect_states[k] != GameTypes.SuspectState.Cleared:
			print("suspect " + str(k) + " is " + str(suspect_states[k]));
			return false;
	return true;

func check_if_only_veronica_isnt_clear(_res) -> void:
	if gotten_veronica_hint: return;
	if not only_veronica_sus(): return;
	#true, we need to run dialogue to remind the player to check on her.
	while UI.dialogue_balloon_visible: await get_tree().process_frame;
	UI.start_dialogue_at_label("misc", "veronica_left")
	pass;

func all_suspects_clear() -> bool:
	for value : GameTypes.SuspectState in suspect_states.values():
		if value != GameTypes.SuspectState.Cleared: return false;
	return true;

func has_any_evidence() -> bool:
	return not collected_evidence.is_empty();

func has_any_items() -> bool:
	var collected_non_used_items : Array[Item] = get_collected_items().filter(func(item : Item): return not item.used_up)
	return not collected_non_used_items.is_empty();

func browse_evidence() -> void:
	selecting_evidence = false;
	journal_opened.emit();
	UI.show_journal(Journal.Page.Suspects);

func finish_browsing_evidence() -> void:
	journal_closed.emit();
	UI.hide_journal();

func select_evidence() -> void:
	exit_early = false;
	selecting_evidence = true;
	journal_opened.emit();
	UI.show_journal(Journal.Page.Suspects);
	await journal_closed; #wait for the user to select a piece of evidence, which closes the journal
	pass;

func finish_selecting_evidence() -> void:
	journal_closed.emit();
	UI.hide_journal();
	pass;
	
# prematurely finish
func exit_selecting_evidence() -> void:
	exit_early = true;
	journal_closed.emit();
	UI.hide_journal();
	pass;

func select_item() -> void:
	exit_early = false;
	if get_collected_items().is_empty():
		selected_item = GameTypes.Items.NoItem;
		return;
	
	selecting_item = true;
	journal_opened.emit();
	UI.show_journal(Journal.Page.Items);
	print(get_viewport().gui_get_focus_owner());
	await journal_closed; #wait for the user to select an item, which closes the journal
	pass;

func finish_selecting_item() -> void:
	selecting_item = false;
	journal_closed.emit();
	UI.hide_journal();
	pass;

func collect_item(id : GameTypes.Items) -> void:
	if collected_items.has(id):
		return;
	collected_items[id] = true;
	evidence_collected.emit();
	item_collected.emit(id);

func has_item(id : GameTypes.Items) -> bool:
	return collected_items.has(id);

func get_collected_items() -> Array[Item]:
	var result : Array[Item] = [];
	for id in collected_items:
		result.append(all_items[id]);
	return result;

func make_item_used_up(id : GameTypes.Items) -> void:
	if not collected_items.has(id): return;
	else: all_items.get(id).used_up = true;

func any_unviewed_new_items() -> bool:
	return not get_collected_items().filter(func(i : Item): return i.new).is_empty();

func collect_evidence(id : Evidence.Enum) -> void:
	if collected_evidence.has(id):
		return;
	collected_evidence[id] = true;
	evidence_collected.emit();

func has_evidence(id : Evidence.Enum) -> bool:
	return collected_evidence.has(id);

func get_collected_evidence() -> Array[Evidence]:
	var result : Array[Evidence] = [];
	for id in collected_evidence:
		result.append(all_evidence[id]);
	return result;

func any_unviewed_new_suspect_evidence() -> bool:
	return not get_collected_evidence().filter(func(e : Evidence): return e.associated_suspect != GameTypes.Suspects.None and e.new).is_empty();

func any_unviewed_new_misc_evidence() -> bool:
	return not get_collected_evidence().filter(func(e : Evidence): return e.associated_suspect == GameTypes.Suspects.None and e.new).is_empty();


func teleport_player_to_room_point(point : RoomPoint.RoomPoints) -> void:
	player.global_position = room_locations[point];

func go_to_room(point : RoomPoint.RoomPoints) -> void:
	if not room_locations.has(point):
		error_string("No room location for point " + RoomPoint.RoomPoints.find_key(point));
		return;
	in_room_transition = true;
	player.can_move = false;
	
	#play sound for transition
	if point == RoomPoint.RoomPoints.FirstFloorCenter or point == RoomPoint.RoomPoints.SecondFloorCenter or point == RoomPoint.RoomPoints.ThirdFloorCenter:
		elevator_sound.play();
	else:
		door_open_sound.play();

	if point == RoomPoint.RoomPoints.Room10: entering_bar_room.emit();
	elif point == RoomPoint.RoomPoints.Room30: entering_grandma_room.emit();
	elif point == RoomPoint.RoomPoints.OutsideDoor: entering_outside.emit();
	
	await UI.cover_screen_transition();
	player.global_position = room_locations[point];
	await UI.uncover_screen_transition();
	player.can_move = true;
	
	#see if there's a room name to display
	if RoomPoint.ROOM_NAMES_BY_POINT.has(point):
		UI.show_room_indicator(RoomPoint.ROOM_NAMES_BY_POINT[point]);
	
	#when we go inside from outside or outside from inside, we change the lowpass on the city ambiance sound
	if (last_room_point == RoomPoint.RoomPoints.OutsideSpawn or last_room_point == RoomPoint.RoomPoints.OutsideDoor and
		point == RoomPoint.RoomPoints.FirstFloorCenter):
		muffle_city_ambiance(true);
	elif (last_room_point != RoomPoint.RoomPoints.OutsideSpawn or last_room_point != RoomPoint.RoomPoints.OutsideDoor and 
		point == RoomPoint.RoomPoints.OutsideDoor):
		muffle_city_ambiance(false);
	
	#change the music track if applicable
	match point:
		RoomPoint.RoomPoints.FirstFloorCenter: MusicManager.play_track(&"floor1");
		RoomPoint.RoomPoints.Room10: MusicManager.play_track(&"barroom");
		RoomPoint.RoomPoints.FirstFloorLeft: MusicManager.play_track(&"floor1");
		RoomPoint.RoomPoints.SecondFloorCenter: MusicManager.play_track(&"floor2");
		RoomPoint.RoomPoints.ThirdFloorCenter: MusicManager.play_track(&"floor3");
	
	last_room_point = point;
	in_room_transition = false;

func muffle_city_ambiance(muffled : bool) -> void:
	var target_hz: float = 600.0 if muffled else 20500.0
	var tween := create_tween()
	
	if muffled:
		AudioServer.set_bus_effect_enabled(city_ambiance_bus, 0, true)

	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(city_ambiance_lowpass, "cutoff_hz", target_hz, 1)
	
	if not muffled:
		tween.tween_callback(AudioServer.set_bus_effect_enabled.bind(city_ambiance_bus, 0, false))

func trash_sound_play():
	trash_sound.play();

func fall_out_of_dumpster_sound_play():
	fall_out_of_dumpster_sound.play();

func ollie_hit_sound_play():
	ollie_hit_sound.play();

func play_suspense_track():
	MusicManager.play_track(&"reveal")

func show_final_newspaper():
	UI.show_final_newspaper()
	pass;
