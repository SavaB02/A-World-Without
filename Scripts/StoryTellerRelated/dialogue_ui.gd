extends Control
class_name DialogueUI

@export var inventory: StoryTellerInventory
@export var available_emojis: Array[EmojiData] = []

@onready var dialogue_text: Label = $Test
@onready var emoji_container: GridContainer = $EmojiSlotContainer

var current_storyteller: StoryTellerData
var storyteller_number: int = 0


func _ready() -> void:
	if inventory == null:
		push_error("Inventory is not assigned")
		return

	next_storyteller.call_deferred()


## Updates the dialogue UI with the selected storyteller's inventory
func select_storyteller(storyteller: StoryTellerData) -> void:
	if storyteller == null:
		return

	if not inventory.storytellers.has(storyteller):
		push_error("Storyteller is not registered in the inventory")
		return

	current_storyteller = storyteller
	dialogue_text.text = storyteller.dialogue_text

	var slots := emoji_container.get_children()
	var emojis := inventory.get_storyteller_emojis(storyteller)

	for i in range(slots.size()):
		var slot := slots[i] as EmojiSlot

		if slot == null:
			continue

		slot.inventory = inventory
		slot.is_storyteller_list = true
		slot.slot_storyteller = storyteller
		slot.slot_index = i

		if i < emojis.size():
			slot.emoji_data = emojis[i]
		else:
			slot.emoji_data = null

		slot.update_display()


## Generates a storyteller with up to three randomly selected emojis
func generate_storyteller() -> StoryTellerData:
	var emoji_pool: Array[EmojiData] = []

	for emoji in available_emojis:
		if emoji != null and not emoji_pool.has(emoji):
			emoji_pool.append(emoji)

	if emoji_pool.is_empty():
		push_error("No emojis available for storyteller generation")
		return null

	emoji_pool.shuffle()

	var new_storyteller := StoryTellerData.new()

	storyteller_number += 1

	new_storyteller.storyteller_name = "Storyteller %d" % storyteller_number

	for i in range(mini(3, emoji_pool.size())):
		new_storyteller.emoji_list[i] = emoji_pool[i]

	return new_storyteller


## Replaces the current storyteller with a newly generated one
func next_storyteller() -> void:
	var new_storyteller := generate_storyteller()

	if new_storyteller == null:
		return

	var previous_storyteller := current_storyteller

	inventory.register_storyteller(new_storyteller)
	select_storyteller(new_storyteller)

	if previous_storyteller != null:
		inventory.remove_storyteller(previous_storyteller)


func _on_next_storyteller_button_pressed() -> void:
	next_storyteller()
