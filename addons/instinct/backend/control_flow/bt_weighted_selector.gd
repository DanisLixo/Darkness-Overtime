@icon("../../icons/bt_weighted_selector.svg")
@tool
class_name BTWeightedSelector
extends BTControlFlow

var random_generator : RandomNumberGenerator

var children_props : Dictionary[String, BehaviorTree]
@export_storage var children_weights : Dictionary[String, float]

func _ready() -> void:
	get_tree_children()
	random_generator = RandomNumberGenerator.new()
	if Engine.is_editor_hint():
		child_order_changed.connect(_tree_changed)
		_tree_changed()

func _tick(delta : float) -> TickReturn:
	return children[random_generator.rand_weighted(children_weights.values())]._tick(delta)

func _tree_changed():
	await get_tree().process_frame
	get_tree_children()
	notify_property_list_changed()
	
func _get_property_list() -> Array[Dictionary]:
	var property_list : Array[Dictionary] = []
	if children.is_empty():
		children_weights.clear()
	for child in children:
		property_list.append({
			"name": "children/" + child.name.to_snake_case(),
			"type": TYPE_FLOAT,
			"usage": PROPERTY_USAGE_DEFAULT,
			"hint": PROPERTY_HINT_RANGE,
			"hint_string": "0.,1.,or_greater"
		})
		if not children_weights.has(child.name.to_snake_case()):
			children_weights[child.name.to_snake_case()] = 1.0

	return property_list
	
func _property_can_revert(property : StringName) -> bool:
	return property.begins_with("children/")

func _property_get_revert(property: StringName) -> Variant:
	if property.begins_with("children/"):
		return 1.0
	return null
	
func _get(property: StringName) -> Variant:
	if property.begins_with("children/"):
		return children_weights[property.trim_prefix("children/")]
	return null
	
func _set(property: StringName, value: Variant) -> bool:
	if property.begins_with("children/"):
		children_weights[property.trim_prefix("children/")] = value
		return true
	return false
