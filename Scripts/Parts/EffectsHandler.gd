##Holds StatusEffects, gets called by anything using the trigger_event method.
##
##Class meant for storage and handling of status effects by override_action()
class_name StatusEffectsHandlerNew
extends Node

signal effect_added(effect:StatusEffect) 
signal effect_deleted(effect:StatusEffect)

@onready var parent: Node3D = get_parent()

var effects: Dictionary[StatusEffect, StringName]
var items : Array[ItemResource]
var component_stats : Dictionary[Script, ComponentStats]
var components : Dictionary[Script, Node]

var value_defaults : Dictionary[StringName, Variant] = {
	"parent.scale": Vector3(1., 1., 1.),
	"parent.sprite.modulate": Color(1.0, 1.0, 1.0, 1.0)
}
var value_statics : Dictionary[StringName, Variant]
var effect_overrides : Dictionary[StringName, Variant]

static var property_list : Dictionary[StringName, Array]


func _ready() -> void:
	_register_components.call_deferred()


func _physics_process(delta: float) -> void:
	for effect in effects:
		effect._tick(delta)


static func _static_init() -> void:
	var global_classes: Array[Dictionary] = ProjectSettings.get_global_class_list()
	var class_scripts : Array[Dictionary]
	
	var parent_map: Dictionary[StringName, StringName] = {}
	for class_info in global_classes:
		parent_map[class_info.class] = class_info.base

	for class_info in global_classes:
		var current_base: StringName = class_info.base

		while current_base != &"":
			if current_base == &"ComponentStats":
				class_scripts.append(class_info)
				break
			current_base = parent_map.get(current_base, &"")
			
	for script in class_scripts:
		var script_instance : Script = load(script.path)
		var prop_list = script_instance.get_script_property_list()
		property_list.set(script.class, prop_list)


func _register_components():
	for node : Node in parent.get_children().filter(func(node): return !(node is StatusEffectsHandlerNew)):
		if node.is_in_group(&"StatusAffectable"):
			assert(node.get_script().get_global_name() != &"", "%s must be declared with class_name!" %node.name)
			if "effects_handler" in node:
				node.effects_handler = self
			components.set(node.get_script(), node)
			for prop in node.get_property_list():
				if node.get(prop.name) is ComponentStats:
					component_stats.set(node.get(prop.name).get_script(), node.get(prop.name))
					for key in node.get(prop.name)._register_values():
						var new_key : StringName = StringName("%s.%s" %[node.get(prop.name).get_script().get_global_name(), key])
						value_defaults.set(new_key, node.get(prop.name)._register_values()[key])
	
	_rebuild_static()


func update_effects(new_effects : Array[StatusEffect] = []) -> void:
	for effect in new_effects:
		var eff_copy = effect.duplicate(true)
		eff_copy.parent = parent
		eff_copy.effects_handler = self
		
		eff_copy._start()
		effects.set(eff_copy, eff_copy.effect_id)
		effect_added.emit(eff_copy)
		
	_rebuild_static()


func set_default_value(value_name:StringName, value:Variant):
	value_defaults.set(value_name, value)
	_rebuild_static()


func override_action(type: StatusEffect.ActionType) -> Dictionary[StringName, Variant]:
	effect_overrides = value_statics.duplicate(true)
	for effect in _sort_priority():
		effect.apply_dynamic(type)
	parent.scale = effect_overrides.get("parent.scale", Vector3.ONE)
	parent.sprite.modulate = effect_overrides.get("parent.sprite.modulate", Color.WHITE)
	return effect_overrides


func delete_effect(effect:StatusEffect):
	effect_deleted.emit(effect)
	effects.erase(effect)
	_rebuild_static()


func add_item(item_data: ItemResource):
	items.append(item_data)
	update_effects(item_data.status_effects)


func _rebuild_static() -> void:
	value_statics = value_defaults.duplicate(true)
	for effect in _sort_priority():
		effect.apply_static()


func _sort_priority() -> Array[StatusEffect]:
	var _sorted_arr : Array[StatusEffect]
	_sorted_arr = effects.keys()
	
	_sorted_arr.sort_custom(func(a:StatusEffect, b:StatusEffect):
		return a.effect_priority < b.effect_priority
		)
	return _sorted_arr


func get_default_property(class_type : Script, variable : StringName) -> Variant:
	if not script_inherits_from(class_type, ComponentStats):
		push_error(class_type.get_global_name() + " is not an instance of ComponentStats")
		return null

	var prop_list = property_list.get(class_type.get_global_name())
	var name_in_class : bool = not prop_list.filter(func(prop): return prop.name == variable).is_empty()
	var class_in_self : bool = component_stats.has(class_type)
	if not class_in_self:
		push_error(class_type.get_global_name() + " not in " + parent.name)
		return null
		
	if name_in_class:
		return value_defaults[class_type.get_global_name() + "." + variable]

	var prop_names : Array[String]
	for prop in prop_list:
		prop_names.append(prop.name)
	push_error(variable + " not found in class " + class_type.get_global_name() + "(Did you mean %s?)" % Global.get_closest_string(variable, prop_names))
	return null


func get_static_property(class_type : Script, variable : StringName) -> Variant:
	if not script_inherits_from(class_type, ComponentStats):
		push_error(class_type.get_global_name() + " is not an instance of ComponentStats")
		return null

	var prop_list = property_list.get(class_type.get_global_name())
	var name_in_class : bool = not prop_list.filter(func(prop): return prop.name == variable).is_empty()
	var class_in_self : bool = component_stats.has(class_type)
	if not class_in_self:
		push_error(class_type.get_global_name() + " not in " + parent.name)
		return null
		
	if name_in_class:
		return value_statics[class_type.get_global_name() + "." + variable]

	var prop_names : Array[String]
	for prop in prop_list:
		prop_names.append(prop.name)
	push_error(variable + " not found in class " + class_type.get_global_name() + "(Did you mean %s?)" % Global.get_closest_string(variable, prop_names))
	return null


static func get_override_property(class_type : Script, variable : StringName, override_properties : Dictionary[StringName, Variant]):
	if not script_inherits_from(class_type, ComponentStats):
		push_error(class_type.get_global_name() + " is not an instance of ComponentStats")
		return null

	var prop_list = property_list.get(class_type.get_global_name())
	var name_in_class : bool = not prop_list.filter(func(prop): return prop.name == variable).is_empty()
	if name_in_class:
		return override_properties[class_type.get_global_name() + "." + variable]

	var prop_names : Array[String]
	for prop in prop_list:
		prop_names.append(prop.name)
	push_error(variable + " not found in class " + class_type.get_global_name() + "(Did you mean %s?)" % Global.get_closest_string(variable, prop_names))
	return null


func set_default_property(class_type : Script, variable : StringName, new_value : Variant, enforce_type : bool = false) -> void:
	if not script_inherits_from(class_type, ComponentStats):
		push_error(class_type.get_global_name() + " is not an instance of ComponentStats")
		return
	var prop_list = property_list.get(class_type.get_global_name())
	var name_in_class : bool = not prop_list.filter(func(prop): return prop.name == variable).is_empty()
	var class_in_self : bool = component_stats.has(class_type)
	if not class_in_self:
		push_error(class_type.get_global_name() + " not in " + parent.name)
		return 

	if name_in_class:
		var variable_type = typeof(value_statics[class_type.get_global_name() + "." + variable])
		if typeof(new_value) != variable_type and enforce_type:
			push_error("Type of new_value (" + type_string(typeof(new_value)) + \
			") is not the same as " + variable + "(" + type_string(variable_type) + ")")
			return

		value_defaults[class_type.get_global_name() + "." + variable] = new_value
		return

	var prop_names : Array[String]
	for prop in prop_list:
		prop_names.append(prop.name)
	push_error(variable + " not found in class " + class_type.get_global_name() + "(Did you mean %s?)" % Global.get_closest_string(variable, prop_names))


func set_static_property(class_type : Script, variable : StringName, new_value : Variant, enforce_type : bool = false) -> void:
	if not script_inherits_from(class_type, ComponentStats):
		push_error(class_type.get_global_name() + " is not an instance of ComponentStats")
		return

	var prop_list = property_list.get(class_type.get_global_name())
	var name_in_class : bool = not prop_list.filter(func(prop): return prop.name == variable).is_empty()
	var class_in_self : bool = component_stats.has(class_type)

	if not class_in_self:
		push_error(class_type.get_global_name() + " not in " + parent.name)
		return

	if name_in_class:
		var variable_type = typeof(value_statics[class_type.get_global_name() + "." + variable])
		if typeof(new_value) != variable_type and enforce_type:
			push_error("Type of new_value (" + type_string(typeof(new_value)) + \
			") is not the same as " + variable + "(" + type_string(variable_type) + ")")
			return

		value_statics[class_type.get_global_name() + "." + variable] = new_value
		return

	var prop_names : Array[String]
	for prop in prop_list:
		prop_names.append(prop.name)
	push_error(variable + " not found in class " + class_type.get_global_name() + "(Did you mean %s?)" % Global.get_closest_string(variable, prop_names))


func get_component(component : Script) -> Node:
	if component.get_global_name() == "":
		push_error("The component should be named with class_name!")
		return null
	if not components.has(component):
		push_error(component.get_global_name() + " not found in the StatusEffectHandler component list! (Forgot to add it to the scene?)")
		return null
	return components[component]


func get_component_property(component : Script, property : StringName) -> Variant:
	if component.get_global_name() == "":
		push_error("The component should be named with class_name!")
		return null
	if not components.has(component):
		push_error(component.get_global_name() + " not found in the StatusEffectHandler component list! (Forgot to add it?)")
		return null
	if property not in components[component]:
		push_error(property + " not found in component " + component.get_global_name())
		return null
	return components[component].get(property)


func set_component_property(component : Script, property : StringName, new_value : Variant, enforce_type : bool = false) -> void:
	if component.get_global_name() == "":
		push_error("The component should be named with class_name!")
		return
	if not components.has(component):
		push_error(component.get_global_name() + " not found in the StatusEffectHandler component list! (Forgot to add it?)")
		return
	if property not in components[component]:
		push_error(property + " not found in component " + component.get_global_name())
		return
	if typeof(component.get(property)) != typeof(new_value) and enforce_type:
		push_error(property + " (" + type_string(typeof(component.get(property))) + ") is not the same type as new_value (" + type_string(new_value) +")")
		return
		
	components[component].set(property, new_value)


static func script_inherits_from(child_script: Script, parent_script: Script) -> bool:
	if child_script == null or parent_script == null:
		return false
	var current: Script = child_script
	while current != null:
		if current == parent_script:
			return true
		current = current.get_base_script()
		
	return false
