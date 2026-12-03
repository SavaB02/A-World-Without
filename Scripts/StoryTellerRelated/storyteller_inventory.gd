extends Node
class_name StoryTellerInventory

@export var storytellers: Array[StoryTellerData] = []

## Stores the current inventory of each registered storyteller
var storyteller_slots: Dictionary = {}


func _ready() -> void:
	initialise_inventory()


## Initialises the inventories of predefined storytellers
func initialise_inventory() -> void:
	storyteller_slots.clear()

	for storyteller in storytellers:
		if storyteller == null:
			continue

		storyteller_slots[storyteller] = storyteller.emoji_list.duplicate()


## Returns the current emoji inventory of a storyteller
func get_storyteller_emojis(storyteller: StoryTellerData) -> Array:
	if not storyteller_slots.has(storyteller):
		return []

	return storyteller_slots[storyteller].duplicate()


## Updates an individual storyteller inventory slot
func set_storyteller_emoji(
	storyteller: StoryTellerData,
	slot_index: int,
	emoji: EmojiData
) -> void:
	if not storyteller_slots.has(storyteller):
		push_error("Storyteller is not registered in the inventory")
		return

	var slots: Array = storyteller_slots[storyteller]

	if slot_index < 0 or slot_index >= slots.size():
		push_error("Invalid emoji slot index")
		return

	slots[slot_index] = emoji


## Registers a new storyteller and creates their inventory
func register_storyteller(storyteller: StoryTellerData) -> void:
	if storyteller == null or storytellers.has(storyteller):
		return

	storytellers.append(storyteller)
	storyteller_slots[storyteller] = storyteller.emoji_list.duplicate()


## Removes a storyteller and their inventory
func remove_storyteller(storyteller: StoryTellerData) -> void:
	storytellers.erase(storyteller)
	storyteller_slots.erase(storyteller)
