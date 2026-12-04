@tool
@icon("../../icons/bt_set_variable.svg")
##Runs a standard condition on a singular value from a node and returns [enum SUCCESS] or [enum FAILURE]
##
##The (second) most crucial node of [BehaviorTree]s, checks if a condition is true and returns 
##[enum SUCCESS] if true and [enum FAILURE] if false and never returns [enum RUNNING]
class_name BTSetVariable
extends BTLeaf

##The node to get the variable from
@export var node : Node:
	set(new_value):
		node = new_value
		notify_property_list_changed()

@export var get_from_another_node : bool = false:
	set(new_value):
		get_from_another_node = new_value
		notify_property_list_changed()

##Allows you to run a chunk of code and check any variable against any other variable.
##[br]BE CAUTIOUS, AS THERE IS NO TYPE-SAFETY
@export var advanced_set : bool = false:
	set(new_value):
		advanced_set = new_value
		notify_property_list_changed()

@export_custom(PROPERTY_HINT_EXPRESSION, "") var code_block: String = "Insert the node name(s) in snake_case to use them"

##The variable to check for a conditional
@export var variable : StringName: 
	get:
		return variable
	set(new_value):
		variable = new_value
		_variable_changed(&"new_value", node, variable)

@export var getter_node : Node:
	set(new_value):
		getter_node = new_value
		notify_property_list_changed()
		
@export_storage var getter_variable : StringName:
	set(new_value):
		getter_variable = new_value
		_variable_changed(&"getter_value", getter_node, getter_variable)

@export_storage var getter_value : Variant

##The value that will be checked against
@export_storage var new_value : Variant

@export_tool_button("Check Expression", "CheckBox") var _check_action := execute_expression

@export_storage var value_properties : Dictionary[StringName, Dictionary] = {
	&"new_value":{
		&"default": null,
		&"hint_string": "",
		&"hint": PROPERTY_HINT_NONE,
		&"type": -1,
	},
	&"getter_value":{
		&"default": null,
		&"hint_string": "",
		&"hint": PROPERTY_HINT_NONE,
		&"type": -1,
	}
}

var code_expression : Expression = Expression.new()
var message_pushed : bool = false
var code_input_names : PackedStringArray:
	get:
		var new_input_names : PackedStringArray
		if node:
			new_input_names.append(node.name.to_snake_case())
		if get_from_another_node and getter_node:
			new_input_names.append(getter_node.name.to_snake_case())
		code_input_names = new_input_names
		return code_input_names

func _ready() -> void:
	if not Engine.is_editor_hint():
		if advanced_set:
			var error = code_expression.parse(code_block, code_input_names)
			if error != OK:
				assert(false, "Parse error: " + code_expression.get_error_text())

func _tick(delta : float) -> TickReturn:
	if not node:
		push_error("'node' not specified")
		return TickReturn.FAILURE
	
	if advanced_set:
		code_expression.execute([node, getter_node], self)
		if not code_expression.has_execute_failed():
			return TickReturn.SUCCESS
		return TickReturn.FAILURE
	
	if not get_from_another_node:
		node.set(variable, new_value)
		return TickReturn.SUCCESS
	else:
		if not getter_node:
			push_error("'getter_node' not specified")
			return TickReturn.FAILURE
		
		node.set(variable, getter_node.get(getter_variable))
		return TickReturn.SUCCESS
			
	return TickReturn.FAILURE
	
func _validate_property(property: Dictionary) -> void:
	match property.name:
		"new_value":
			if value_properties[&"new_value"][&"type"] != -1:
				var usage := PROPERTY_USAGE_DEFAULT
				if value_properties[&"new_value"][&"type"] == TYPE_NIL:
					usage |= PROPERTY_USAGE_NIL_IS_VARIANT
				property.type = value_properties[&"new_value"][&"type"]
				property.usage = usage if not get_from_another_node and not advanced_set else PROPERTY_USAGE_NONE
				property.hint = value_properties[&"new_value"][&"hint"]
				property.hint_string = value_properties[&"new_value"][&"hint_string"]
				
				property.usage |= PROPERTY_USAGE_READ_ONLY if not node else 0
		"getter_node":
			property.usage = PROPERTY_USAGE_STORAGE
			if get_from_another_node:
				property.usage = PROPERTY_USAGE_DEFAULT
				if value_properties[&"getter_value"][&"type"] != -1:
					if not message_pushed:
						if value_properties[&"getter_value"][&"type"] !=\
						 value_properties[&"new_value"][&"type"]:
							
							push_error("Selected getter_value is not the same type as the new_value")
						else:
							
							print("'getter_value' is a valid property: " + getter_variable)
						message_pushed = true
				else:
					message_pushed = false
		"getter_variable":
			property.usage = PROPERTY_USAGE_DEFAULT if\
			 get_from_another_node and not advanced_set else PROPERTY_USAGE_STORAGE
			property.usage |= PROPERTY_USAGE_READ_ONLY if not getter_node else 0
		"code_block":
			property.usage = PROPERTY_USAGE_DEFAULT if\
			 advanced_set else PROPERTY_USAGE_STORAGE
		"_check_action":
			property.usage = PROPERTY_USAGE_EDITOR if\
			 advanced_set else PROPERTY_USAGE_NONE
		"variable":
			property.usage = PROPERTY_USAGE_STORAGE if advanced_set else\
			 PROPERTY_USAGE_DEFAULT
			
			property.usage |= PROPERTY_USAGE_READ_ONLY if\
			 not node else 0
			
		
	
func _property_can_revert(property : StringName) -> bool:
	if property == "new_value":
		return true
	return false

func _property_get_revert(property: StringName) -> Variant:
	if property in value_properties:
		return value_properties[property][&"default"]
	return null
	
func execute_expression() -> bool:
	var error : Error = code_expression.parse(code_block, code_input_names)
	if error != OK:
		if Engine.is_editor_hint():
			push_error("Parse error: ", code_expression.get_error_text())
		return false
	code_expression.execute([node, getter_node], self)
	if not code_expression.has_execute_failed():
		if Engine.is_editor_hint():
			print("Code has been executed succesfully")
		return true
	return false

func _variable_changed(variable_type:StringName, val_node : Node, variable_name:StringName) -> void:
	if variable_name == &"":
		_clear_variable_info(variable_type)
		return
	if not val_node:
		return

	var info := get_script_var(val_node, variable_name)
	if variable_name in val_node and info.is_empty():
		info = val_node.get_property_list().filter(func(p): return p.name == variable_name)[0]
	if !info.is_empty():
		var new_type : int = info[&"type"]
		if new_type != value_properties[variable_type][&"type"]:
			value_properties[variable_type][&"default"] = null if new_type == TYPE_NIL else type_convert(null, new_type)
			set(variable_type, value_properties[variable_type][&"default"])
		value_properties[variable_type][&"type"] = new_type
		value_properties[variable_type][&"hint"] = info[&"hint"]
		value_properties[variable_type][&"hint_string"] = info[&"hint_string"]

		if new_type == TYPE_OBJECT and value_properties[variable_type][&"hint"] == PROPERTY_HINT_NONE:
			var cls : String = info[&"class_name"]
			if cls != "":
				value_properties[variable_type][&"hint_string"] = cls
				value_properties[variable_type][&"hint"] = PROPERTY_HINT_NODE_TYPE if\
				 _is_node_class(cls) else PROPERTY_HINT_RESOURCE_TYPE
		notify_property_list_changed()

func _clear_variable_info(type:StringName) -> void:
	value_properties[type][&"type"] = -1
	value_properties[type][&"hint"] = PROPERTY_HINT_NONE
	value_properties[type][&"hint_string"] = ""
	set(type, null)
	notify_property_list_changed()

func get_script_var(node_to_eval: Node, var_name: StringName) -> Dictionary:
	var script: Script = node_to_eval.get_script()
	if script:
		var found_value : Array[Dictionary] = script.get_script_property_list().filter(func(p):
			return p.name == var_name)
		if !found_value.is_empty():
			return found_value[0]
	return {}

func _is_node_class(cls : String) -> bool:
	if ClassDB.class_exists(cls):
		return ClassDB.is_parent_class(cls, &"Node")
	for c in ProjectSettings.get_global_class_list():
		if c.class == cls:
			var base : String = c.base
			return base == "Node" or _is_node_class(base)
	return false
