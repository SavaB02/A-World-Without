extends PanelContainer
class_name EmojiSlot

signal slot_updated

@export var emoji_data: EmojiData

@onready var texture: TextureRect = $EmojiTexture
@onready var emojiname: Label = $LabelControl/EmojiName

var slot_role_data: SlotRoleData

## Storyteller inventory slot identity
var slot_storyteller: StoryTellerData
var slot_index: int = -1
var inventory: StoryTellerInventory
var is_storyteller_list: bool = false


func _ready() -> void:
	update_display()


## Updates the visual representation of the slot
func update_display() -> void:
	if emoji_data != null:
		texture.texture = emoji_data.texture
	else:
		texture.texture = null

	if slot_role_data != null:
		emojiname.text = slot_role_data.slot_role
		tooltip_text = slot_role_data.description

	elif emoji_data != null:
		emojiname.text = emoji_data.name
		tooltip_text = ""

	else:
		emojiname.text = ""
		tooltip_text = ""

	slot_updated.emit()


## Creates drag data and a visual preview
func _get_drag_data(_at_position: Vector2) -> Variant:
	if emoji_data == null:
		return null

	var preview := TextureRect.new()
	preview.texture = emoji_data.texture
	preview.custom_minimum_size = Vector2(48, 48)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	set_drag_preview(preview)

	return {"source": self}


## Checks whether the dragged emoji can be dropped into this slot
func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if not data is Dictionary:
		return false

	var source = data.get("source")

	if not source is EmojiSlot:
		return false

	return source != self and source.emoji_data != null


## Handles the drop operation
func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var source: EmojiSlot = data["source"]
	source.move_emoji_to(self)


## Moves or swaps emojis between two slots
func move_emoji_to(target: EmojiSlot) -> void:
	if target == null or target == self:
		return

	if emoji_data == null:
		return

	var moving_emoji: EmojiData = emoji_data

	emoji_data = target.emoji_data
	target.emoji_data = moving_emoji

	sync_storyteller_inventory()
	target.sync_storyteller_inventory()

	update_display()
	target.update_display()


## Clears the current emoji without removing the slot's role
func clear_slot() -> void:
	emoji_data = null
	sync_storyteller_inventory()
	update_display()


## Synchronises the slot with its storyteller inventory
func sync_storyteller_inventory() -> void:
	if not is_storyteller_list or inventory == null:
		return

	if slot_storyteller == null or slot_index < 0:
		return

	inventory.set_storyteller_emoji(
		slot_storyteller,
		slot_index,
		emoji_data
	)
