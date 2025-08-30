#Raycast from player's camera and player himself needs to be linked for this to work

extends Node3D
var collider : PhysicsBody3D
var collision_point_local = null
@onready var InteractRay : RayCast3D = $"../PivotH/PivotY/RayCast3D"
@onready var player = $".."
@onready var inventory_node = null
@onready var active_item_spot = null
@export var push_strength : int = 500
@export var drag_curve : Curve
@export var drag_strength : float = 20
var dragged_object : RigidBody3D = null
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
@onready var dragging_marker: Marker3D = $"../PivotH/PivotY/DraggingMarker"


func _ready():
	pass # Replace with function body.


func _process(_delta):
	if is_multiplayer_authority():
		handle_interactions()

func handle_interactions():
	
	collider = InteractRay.get_collider()
	#$"../InventoryNode/DebugLabel".text = collider.name if collider else ''
	
	if Input.is_action_just_pressed("Interact") and collider:
		collision_point_local = collider.to_local(InteractRay.get_collision_point())
	# Picking up
		var pickupable = collider.find_child('Pickupable')
		var talkable = collider.find_child('ConversationNode')
		if pickupable:
			inventory_node.pick_up.rpc(collider.get_path())
			pickupable.interact.rpc(player.name)
			return
		if talkable:
			talkable.start_conversation()
			return
	
	# Interacting with objects like mechanisms, doors etc
		if collider.has_method('Interact'): 
			print('Interacting: ', collider.name)
			#$"../InventoryNode/DebugLabel2".text = 'Interacted with ' + collider.name
			collider.interact()
			return
	
	# Getting in the car / switching characters etc. Arguments: player node, player camera
		elif collider.has_method('make_active'): 
			collider.make_active(player, $"../Anchor/Camera")
			player.get_parent().remove_child(player)
			return
	
	# Setting an object to drag
		elif collider.is_in_group('Draggable') and collider is RigidBody3D:
			print('Dragging: ', collider.name)
			dragged_object = collider
			dragged_object.angular_damp *= 10
			if dragged_object.freeze: dragged_object.freeze = false
	
	 #Push an object
		elif collider is RigidBody3D:
				var impulse = player.position.direction_to(collider.position).normalized()*push_strength
				collider.apply_central_force(impulse)
				#$"../InventoryNode/DebugLabel2".text = 'Pushed ' + collider.name
	
	# Dragging large objects
	if Input.is_action_just_released("Interact") and dragged_object != null: 
		dragged_object.angular_damp /= 10
		dragged_object.linear_damp = 1
		dragged_object = null
	if dragged_object: 
		var force = dragged_object.to_global(collision_point_local).direction_to(dragging_marker.global_position) * drag_strength
		var distance = dragged_object.to_global(collision_point_local).distance_to(dragging_marker.global_position)
		force *= distance
		dragged_object.apply_force(force, dragged_object.to_global(collision_point_local) - dragged_object.global_position)
		dragged_object.linear_damp = 5 - (5 * dragged_object.linear_velocity.normalized().dot(dragged_object.global_position.direction_to(dragging_marker.global_position)))
