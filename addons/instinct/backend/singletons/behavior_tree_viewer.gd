extends CanvasLayer

@onready var tab_container: TabContainer = $AspectRatioContainer/FoldableContainer/TabContainer

var behavior_trees : Array[Tree]

func add_behavior_tree(root:BTRoot):
	var new_tree : Tree = Tree.new()
	var new_root : TreeItem = new_tree.create_item()
	new_root.set_text(0, root.name)
	new_root.add_button(0, load("res://Assets/Sprites/bullets/bullet_1.png"), 0, false, 'what', 'the fuck')
	tab_container.add_child(new_tree)
	behavior_trees.append(new_tree)
	
	var child : BehaviorTree = root.get_child(0)
	var new_child : TreeItem = new_tree.create_item(new_root)
	new_child.set_text(0, child.name)
	
	pass
func _get_tree_nested(node: Node) -> Dictionary:
	var children: Array[Dictionary] = []
	for child in node.get_children():
		children.append(_get_tree_nested(child))
	return {"node": node, "children": children}
