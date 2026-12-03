extends Resource
class_name StoryTellerData

@export var storyteller_name: String
@export_multiline() var dialogue_text: String
@export var emoji_list: Array[EmojiData] = [null, null, null]
