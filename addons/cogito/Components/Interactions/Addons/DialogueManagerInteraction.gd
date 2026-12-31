extends InteractionComponent
## Starts a Dialogue Manager conversation when the player interacts with the parent object.
## Based on COGITO's optional Dialogue Manager interaction, enabled for this project.
## Usage: add this scene to an interactable object, set input_map_action and interaction_text, and assign a .dialogue file.

@export var dialogue_resource : DialogueResource
@export var dialogue_cue : String = "start"

var player_interaction_component : PlayerInteractionComponent
var balloon : Node


func on_input(_event: InputEvent) -> void:
	# Only sits on the input stack so the player can't move. Dialogue Manager reads its own input.
	pass


func interact(_player_interaction_component: PlayerInteractionComponent) -> void:
	if is_disabled or is_instance_valid(balloon):
		return
	player_interaction_component = _player_interaction_component
	start_dialogue()


func start_dialogue() -> void:
	InputRouter.push(on_input)
	if InputHelper.device_index == -1:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	player_interaction_component.get_parent().toggled_interface.emit(true)
	DialogueManager.dialogue_ended.connect(stop_dialogue)
	balloon = DialogueManager.show_dialogue_balloon(dialogue_resource, dialogue_cue)
	was_interacted_with.emit(interaction_text, input_map_action)


func stop_dialogue(ended_resource: DialogueResource) -> void:
	if ended_resource != dialogue_resource:
		return
	DialogueManager.dialogue_ended.disconnect(stop_dialogue)
	balloon = null
	player_interaction_component.get_parent().toggled_interface.emit(false)
	InputRouter.remove(on_input)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Closes the conversation early, for example from a cutscene or a game event.
func abort_dialogue() -> void:
	if not is_instance_valid(balloon):
		return
	balloon.queue_free()
	stop_dialogue(dialogue_resource)
