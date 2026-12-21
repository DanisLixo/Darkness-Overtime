@tool
extends BTCondition

@export_storage var selected_script: Script
@export var component_stats : StringName = &"None"
@export var component_property : StringName = &"None"
@export var target_var : StringName = &"target"
@export var check_type : LimboUtility.CheckType = LimboUtility.CheckType.CHECK_EQUAL

func _validate_property(property: Dictionary) -> void:
	if property.name == &"component_stats":
		var valid_classes: PackedStringArray = ["None"]
		for class_info in ProjectSettings.get_global_class_list():
			var scr: Script = load(class_info["path"])
			if scr and _inherits_from(scr, ComponentStats):
				valid_classes.append(class_info["class"])
				
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = ",".join(valid_classes)

	if property.name == &"component_property":
		var properties : PackedStringArray = ["None"]
		for comp_property in selected_script.get_script_property_list():
			if comp_property.usage & PROPERTY_USAGE_EDITOR:
				properties.append(comp_property.name)
				
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = ",".join(properties)


func _get(property: StringName) -> Variant:
	if property == &"component_stats":
		return selected_script.get_global_name() if selected_script else "None"
	return null

func _set(property: StringName, value: Variant) -> bool:
	if property == &"component_stats":
		if value == "None" or value == "":
			selected_script = null
		else:
			for info in ProjectSettings.get_global_class_list():
				if info["class"] == value:
					selected_script = load(info["path"])
					break
		return true
	return false

func _inherits_from(script: Script, base_class: Script) -> bool:
	var current: Script = script.get_base_script()
	while current != null:
		if current == base_class:
			return true
		current = current.get_base_script()
	return false


func _generate_name() -> String:
	return "Check if %s.%s %s %s" % [selected_script.get_global_name(), component_property, LimboUtility.get_check_operator_string(check_type), LimboUtility.decorate_var(target_var)]
