extends Resource
class_name SlotRoleData

## Defines the role of the Slot (example: Exposition, Confrontation)
## Defines the ID of the slot (position it takes inside the book)

## Use in book_data resource to add slots to a book

@export var slot_role: String
@export var id: int
@export_multiline() var description: String
