extends Control
class_name BookUI

@export var book_data: BookData
@export var available_books: Array[BookData] = []
@export var type_selector: OptionButton
@export var write_story_button: Button

@onready var container_left: GridContainer = $EmojiSlotContainerLeft
@onready var container_right: GridContainer = $EmojiSlotContainerRight

const EMOJI_SLOT_SCENE: PackedScene = preload("res://Scenes/emoji_slot.tscn")


func _ready() -> void:
	if write_story_button != null:
		write_story_button.disabled = true

	if available_books.is_empty():
		push_error("No available books assigned")
		return

	if type_selector == null:
		push_error("Book type selector is not assigned")
		return

	for book in available_books:
		if book == null or book.book_type == null:
			push_error("Invalid book configuration")
			return

	if not available_books.has(book_data):
		book_data = available_books[0]

	populate_type_selector()
	generate_slots()

	type_selector.item_selected.connect(select_book)


## Returns all book slots in their narrative order
func get_book_slots() -> Array[EmojiSlot]:
	var slots: Array[EmojiSlot] = []

	for container in [container_left, container_right]:
		for child in container.get_children():
			var slot := child as EmojiSlot

			if slot != null:
				slots.append(slot)

	return slots


## Checks whether the book contains any emojis
func has_placed_emojis() -> bool:
	for slot in get_book_slots():
		if slot.emoji_data != null:
			return true

	return false


## Changes the currently selected book
func select_book(index: int) -> void:
	if index < 0 or index >= available_books.size():
		return

	if available_books[index] == book_data:
		return

	if has_placed_emojis():
		type_selector.select(available_books.find(book_data))
		return

	book_data = available_books[index]
	generate_slots()


## Populates the book genre selection button
func populate_type_selector() -> void:
	type_selector.clear()

	for book in available_books:
		type_selector.add_item(book.book_type.type_name)

	type_selector.select(available_books.find(book_data))


## Generates emoji slots based on the selected book configuration
func generate_slots() -> void:
	var total_slots := book_data.slots.size()
	var left_slots := ceili(total_slots / 2.0)

	for container in [container_left, container_right]:
		for child in container.get_children():
			container.remove_child(child)
			child.queue_free()

	for i in range(total_slots):
		var slot := EMOJI_SLOT_SCENE.instantiate() as EmojiSlot

		slot.slot_role_data = book_data.slots[i]

		if i < left_slots:
			container_left.add_child(slot)
		else:
			container_right.add_child(slot)

		slot.slot_updated.connect(update_write_button)

	update_write_button()


## Checks whether all book slots contain emojis
func all_slots_filled() -> bool:
	var slots := get_book_slots()

	if slots.is_empty():
		return false

	for slot in slots:
		if slot.emoji_data == null:
			return false

	return true


## Removes all emojis from the current book
func clear_book() -> void:
	for slot in get_book_slots():
		slot.clear_slot()


## Updates the availability of the Write Story button
func update_write_button() -> void:
	if write_story_button == null:
		return

	write_story_button.disabled = not all_slots_filled()


func _on_clear_button_pressed() -> void:
	clear_book()
