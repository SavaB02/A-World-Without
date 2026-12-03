extends Control
class_name BookDescription

@onready var book_description: Label = $BookDescriptionContainer/BookDescription


func _ready() -> void:
	hide()


## Displays the generated story
func show_description(story: String) -> void:
	book_description.text = story
	show()


func _on_close_button_pressed() -> void:
	hide()
