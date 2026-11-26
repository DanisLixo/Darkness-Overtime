@tool
@icon("../../icons/bt_condition.svg")
##Runs a standard condition on a singular value from a node and returns [enum SUCCESS] or [enum FAILURE]
##
##The (second) most crucial node of [BehaviorTree]s, checks if a condition is true and returns 
##[enum SUCCESS] if true and [enum FAILURE] if false and never returns [enum RUNNING]
class_name BTCondition
extends BTLeaf

##Sized down Variant.Operator enum with only conditional operators
enum Operator {
	EQUAL, NOT_EQUAL, LESS, LESS_EQUAL, GREATER, GREATER_EQUAL
}

##Callables for conditional operators
var operator_callables : Dictionary[Operator, Callable] = {
	Operator.EQUAL: func(a, b) -> bool: return a == b,
	Operator.NOT_EQUAL: func(a, b) -> bool: return a != b,
	Operator.LESS: func(a, b) -> bool: return a < b,
	Operator.LESS_EQUAL: func(a, b) -> bool: return a <= b,
	Operator.GREATER: func(a, b) -> bool: return a > b,
	Operator.GREATER_EQUAL: func(a, b) -> bool: return a >= b,
}

##The node to get the variable from
@export var node : Node:
	set(new_value):
		node = new_value
		notify_property_list_changed()

@export var check_against_node : bool = false:
	set(new_value):
		check_against_node = new_value
		notify_property_list_changed()

##Allows you to run a chunk of code and check any variable against any other variable.
##[br]BE CAUTIOUS, AS THERE IS NO TYPE-SAFETY
@export var advanced_check : bool = false:
	set(new_value):
		advanced_check = new_value
		notify_property_list_changed()

##The conditional to check the variable
@export var operator : Operator = Operator.EQUAL

@export_custom(PROPERTY_HINT_EXPRESSION, "") var code_block: String = "Insert the node name(s) in snake_case to use them"

##The variable to check for a conditional
@export var variable : StringName: 
	get:
		return variable
	set(new_value):
		variable = new_value
		_variable_changed(&"truthy_value", node, variable)

@export var checker_node : Node:
	set(new_value):
		checker_node = new_value
		notify_property_list_changed()
		
@export_storage var checker_variable : StringName:
	set(new_value):
		checker_variable = new_value
		_variable_changed(&"checker_value", checker_node, checker_variable)

@export_storage var checker_value : Variant

##The value that will be checked against
@export_storage var truthy_value : Variant

@export_tool_button("Check Expression", "CheckBox") var _check_action := execute_expression

@export_storage var value_properties : Dictionary[StringName, Dictionary] = {
	&"truthy_value":{
		&"default": null,
		&"hint_string": "",
		&"hint": PROPERTY_HINT_NONE,
		&"type": -1,
	},
	&"checker_value":{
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
		if check_against_node and checker_node:
			new_input_names.append(checker_node.name.to_snake_case())
		code_input_names = new_input_names
		return code_input_names

func _ready() -> void:
	if not Engine.is_editor_hint():
		if advanced_check:
			var error = code_expression.parse(code_block, code_input_names)
			if error != OK:
				assert(false, "Parse error: " + code_expression.get_error_text())

func _tick(delta : float) -> TickReturn:
	if not node and not advanced_check:
		push_error("'node' not specified")
		return TickReturn.FAILURE
	
	if advanced_check:
		var result : bool = code_expression.execute([node, checker_node], self)
		if code_expression.has_execute_failed():
			push_error("Execution error: ", code_expression.get_error_text())
			return TickReturn.FAILURE
		if result == true:
			return TickReturn.SUCCESS
		return TickReturn.FAILURE
	
	if not check_against_node:
		if operator_callables[operator].call(node.get(variable), truthy_value):
			return TickReturn.SUCCESS
	else:
		if not checker_node:
			push_error("'checker_node' not specified")
			return TickReturn.FAILURE
			
		if operator_callables[operator].call(node.get(variable), checker_node.get(checker_variable)):
			return TickReturn.SUCCESS
			
	return TickReturn.FAILURE
	
func _validate_property(property: Dictionary) -> void:
	match property.name:
		"truthy_value":
			if value_properties[&"truthy_value"][&"type"] != -1:
				var usage := PROPERTY_USAGE_DEFAULT
				if value_properties[&"truthy_value"][&"type"] == TYPE_NIL:
					usage |= PROPERTY_USAGE_NIL_IS_VARIANT
				property.type = value_properties[&"truthy_value"][&"type"]
				property.usage = usage if not check_against_node and not advanced_check else PROPERTY_USAGE_NONE
				property.hint = value_properties[&"truthy_value"][&"hint"]
				property.hint_string = value_properties[&"truthy_value"][&"hint_string"]
				
				property.usage |= PROPERTY_USAGE_READ_ONLY if not node else 0
		"checker_node":
			property.usage = PROPERTY_USAGE_STORAGE
			if check_against_node:
				property.usage = PROPERTY_USAGE_DEFAULT
				if value_properties[&"checker_value"][&"type"] != -1:
					if not message_pushed:
						if value_properties[&"checker_value"][&"type"] !=\
						 value_properties[&"truthy_value"][&"type"]:
							
							push_error("Selected checker_value is not the same type as the truthy_value")
						else:
							
							print("'checker_value' is a valid property: " + checker_variable)
						message_pushed = true
				else:
					message_pushed = false
		"checker_variable":
			property.usage = PROPERTY_USAGE_DEFAULT if\
			 check_against_node and not advanced_check else PROPERTY_USAGE_STORAGE
			property.usage |= PROPERTY_USAGE_READ_ONLY if not checker_node else 0
		"operator":
			property.usage = PROPERTY_USAGE_DEFAULT if\
			 not advanced_check else PROPERTY_USAGE_STORAGE
			
			property.usage |= PROPERTY_USAGE_READ_ONLY if\
			 value_properties[&"truthy_value"][&"type"] == TYPE_BOOL else 0
			
			if value_properties[&"truthy_value"][&"type"] == TYPE_BOOL:
				operator = Operator.EQUAL
		"code_block":
			property.usage = PROPERTY_USAGE_DEFAULT if\
			 advanced_check else PROPERTY_USAGE_STORAGE
		"_check_action":
			property.usage = PROPERTY_USAGE_EDITOR if\
			 advanced_check else PROPERTY_USAGE_NONE
		"variable":
			property.usage = PROPERTY_USAGE_STORAGE if advanced_check else\
			 PROPERTY_USAGE_DEFAULT
			
			property.usage |= PROPERTY_USAGE_READ_ONLY if\
			 not node else 0
			
		
	
func _property_can_revert(property : StringName) -> bool:
	if property == "truthy_value":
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
	var result = code_expression.execute([node, checker_node], self)
	if not code_expression.has_execute_failed():
		if Engine.is_editor_hint():
			print("Code has been executed succesfully")
		return result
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
