extends CharacterBody3D

@export var speed: float = 3.0
@export var health: int = 100
@export var damage: int = 10

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D

var player: Node3D = null

func _ready() -> void:
	player = get_tree().current_scene.find_child("Player", true, false)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if player:
		# Указываем агенту конечную точку — позицию игрока
		nav_agent.target_position = player.global_position
		
		# Берем следующую промежуточную точку маршрута в обход стен
		var next_path_pos = nav_agent.get_next_path_position()
		var direction = (next_path_pos - global_position).normalized()
		
		# Поворачиваем зомби в сторону движения по горизонтали
		var look_target = Vector3(next_path_pos.x, global_position.y, next_path_pos.z)
		if global_position.distance_to(look_target) > 0.01:
			look_at(look_target, Vector3.UP)
			
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed

	move_and_slide()

func take_damage(amount: int) -> void:
	health -= amount
	print("Зомби получил урон! Осталось HP: ", health)
	if health <= 0:
		queue_free()
