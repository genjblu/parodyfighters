extends CharacterBody2D

@onready var anim = $AnimatedSprite2D
const SPEED = 240.0
const JUMP_VELOCITY = -400.0
var main_sm: LimboHSM
var crouch = false

func _ready():
	initate_state_machine()
	
func _unhandled_input(event: InputEvent) -> void:
	# Check for roll *before* regular crouch logic on press
	if (abs(velocity.x) >= SPEED - 1.0) and event.is_action_pressed("down"):
		main_sm.dispatch(&"to_roll")
	
	# Regular crouch logic
	if event.is_action_pressed("down"):
		main_sm.dispatch(&"to_crouch")
		crouch = true
	elif event.is_action_released("down"):
		crouch = false
		
func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("left", "right")
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	print(velocity.y)
	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		main_sm.dispatch(&"to_jump")

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	if direction and crouch == false:
		velocity.x = direction * SPEED
		anim.play("Walk")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	
	if direction == -1:
		anim.flip_h = true
	elif direction == 1:
		anim.flip_h = false

	move_and_slide()
	
func initate_state_machine():
	main_sm = LimboHSM.new()
	add_child(main_sm)
	
	var idle_state = LimboState.new().named("Idle").call_on_enter(idle_start).call_on_update(idle_update)
	var walk_state = LimboState.new().named("Walk").call_on_enter(walk_start).call_on_update(walk_update)
	var jump_state = LimboState.new().named("Jump").call_on_enter(jump_start).call_on_update(jump_update)
	var crouch_state = LimboState.new().named("Crouch").call_on_enter(crouch_start).call_on_update(crouch_update)
	var punch_state = LimboState.new().named("Punch").call_on_enter(punch_start).call_on_update(punch_update)
	var run_state = LimboState.new().named("Run").call_on_enter(run_start).call_on_update(run_update)
	var jump_attack_state = LimboState.new().named("Jump_Attack").call_on_enter(jump_attack_start).call_on_update(jump_attack_update)
	var rolling_state = LimboState.new().named("Rolling").call_on_enter(rolling_start).call_on_update(rolling_update)
	
	main_sm.add_child(idle_state)
	main_sm.add_child(walk_state)
	main_sm.add_child(jump_state)
	main_sm.add_child(crouch_state)
	main_sm.add_child(punch_state)
	main_sm.add_child(run_state)
	main_sm.add_child(jump_attack_state)
	main_sm.add_child(rolling_state)
	
	main_sm.initial_state = idle_state
	main_sm.add_transition(idle_state, walk_state, &"to_walk")
	main_sm.add_transition(main_sm.ANYSTATE, idle_state, &"state_ended")
	main_sm.add_transition(main_sm.ANYSTATE, jump_state, &"to_jump")
	main_sm.add_transition(idle_state, crouch_state, &"to_crouch")
	main_sm.add_transition(walk_state, rolling_state, &"to_roll")
	
	main_sm.initialize(self)
	main_sm.set_active(true)
func idle_start():
	anim.play("Idle")
func idle_update(delta: float):
	if velocity.x != 0:
		main_sm.dispatch(&"to_walk")
func walk_start():
	anim.play("Walk")
func walk_update(delta: float):
	if velocity.x == 0:
		main_sm.dispatch(&"state_ended")
func jump_start():
	pass
func jump_update(delta: float):
	if velocity.y != 0:
		anim.play("Jump")
		main_sm.dispatch(&"to_jump")
	elif velocity.y == 0:
		main_sm.dispatch(&"state_ended")
func crouch_start():
	pass
func crouch_update(delta: float):
	if crouch:
		anim.play("Crouch")
	elif crouch == false:
		main_sm.dispatch(&"state_ended")
func punch_start():
	pass
func punch_update(delta: float):
	pass
func run_start():
	pass
func run_update(delta: float):
	pass
func jump_attack_start():
	pass
func jump_attack_update(delta: float):
	pass
func rolling_start():
	anim.play("Rolling")
func rolling_update(delta: float):
	main_sm.dispatch(&"to_roll")
	var direction := Input.get_axis("left", "right")
	anim.play("Rolling")
	velocity.x = direction * 300
	if anim.animation_finished:
		main_sm.dispatch(&"state_ended")
