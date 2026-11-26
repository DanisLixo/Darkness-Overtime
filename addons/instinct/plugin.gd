@tool
extends EditorPlugin

func _enable_plugin() -> void:
	# Add autoloads here.
	add_autoload_singleton("BehaviorTreeViewer", "backend/singletons/behavior_tree_viewer.tscn")
	pass


func _disable_plugin() -> void:
	# Remove autoloads here.
	pass


func _enter_tree() -> void:
	pass


func _exit_tree() -> void:
	pass
