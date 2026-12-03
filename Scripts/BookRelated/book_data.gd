extends Resource
class_name BookData

## Defines what kind of book to create based on:
## Type (can create your own using book_type_data resource)
## Amount of emoji slots it populates (custom amount and role,
## that can be defined using slot_role_data resource)

@export var book_type: BookTypeData
@export var slots: Array[SlotRoleData]
