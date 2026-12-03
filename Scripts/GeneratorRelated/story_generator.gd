extends Node
class_name StoryGenerator

@export var story_library: StoryLibrary

@onready var story_ui: BookDescription = $"../StoryUI"
@onready var book_ui: BookUI = $"../BookUI"


## Generates a story based on the selected genre, slot roles and emojis
func generate_story(book_data: BookData, bookui: BookUI) -> String:
	if book_data == null or book_data.book_type == null:
		push_error("Invalid book configuration")
		return ""

	var genre := book_data.book_type.type_name
	var story_data := find_story_file(genre)

	if story_data.is_empty():
		return ""

	var slots := bookui.get_book_slots()
	var fragments: Array[String] = []

	if slots.is_empty() or slots.size() != book_data.slots.size():
		push_error("Number of roles and UI slots does not match")
		return ""

	for i in range(slots.size()):
		var emoji_slot := slots[i]
		var role_data := book_data.slots[i]

		if role_data == null:
			push_error("Missing role data in slot %d" % i)
			return ""

		if emoji_slot.emoji_data == null:
			push_error("No emoji in slot %d" % i)
			return ""

		var role := role_data.slot_role
		var emoji_id := emoji_slot.emoji_data.id

		var fragment := find_story_rule(story_data, role, emoji_id)

		if fragment.strip_edges().is_empty():
			push_error(
				"Missing story rule: %s, %s, Emoji ID %d" %
				[genre, role, emoji_id]
			)
			return ""

		fragments.append(fragment)

	return "\n\n".join(fragments)


## Generates and displays the story, then clears the book
func _on_button_pressed() -> void:
	if not book_ui.all_slots_filled():
		return

	var story := generate_story(book_ui.book_data, book_ui)

	if story.strip_edges().is_empty():
		push_error("Could not generate a story")
		return

	story_ui.show_description(story)
	book_ui.clear_book()


## Loads and parses a JSON story file
func load_story_file(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)

	if file == null:
		push_error("Could not open story file: " + path)
		return {}

	var json_text := file.get_as_text()
	file.close()

	var data: Variant = JSON.parse_string(json_text)

	if not data is Dictionary:
		push_error("Invalid JSON data: " + path)
		return {}

	return data


## Finds the JSON story file matching the selected genre
func find_story_file(genre: String) -> Dictionary:
	if story_library == null:
		push_error("Story Library is not assigned")
		return {}

	for path in story_library.story_files:
		var story_data := load_story_file(path)

		if story_data.is_empty():
			continue

		if story_data.get("genre", "") == genre:
			return story_data

	push_error("No story file found for genre: " + genre)
	return {}


## Finds the text fragment matching a slot role and emoji ID
func find_story_rule(
	story_data: Dictionary,
	slot_role: String,
	emoji_id: int
) -> String:
	var rules: Variant = story_data.get("rules", [])

	if not rules is Array:
		push_error("Invalid story rules")
		return ""

	for rule in rules:
		if not rule is Dictionary:
			continue

		var rule_role = rule.get("slot_role", "")
		var rule_emoji_id = int(rule.get("emoji_id", -1))
		var rule_text = str(rule.get("text", ""))

		if rule_role == slot_role and rule_emoji_id == emoji_id:
			return rule_text

	return ""
