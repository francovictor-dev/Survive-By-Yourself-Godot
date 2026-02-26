extends CharacterBody2D

@export var score: int = 0
@export var sprite_frames: SpriteFrames
@export var collision_shape: Shape2D
@export var character: CharacterBody2D
@export var actor: Actor

var knockback_velocity = Vector2.ZERO
var knockback_timer = 0.0
var player: Actor
var direction = Vector2.ZERO

func _ready() -> void:
  $AnimatedSprite2D.sprite_frames = sprite_frames
  $AnimatedSprite2D.play("move")
  $CollisionShape2D.shape = collision_shape
  player = get_node("/root/Main/Player")

func _process(delta: float) -> void:
  z_index_update()
  flip_sprite()

func _physics_process(delta):
 follow_player(delta)
 if knockback_timer > 0:
  character.position += knockback_velocity * delta
  knockback_timer -= delta
 else:
  knockback_velocity = Vector2.ZERO

func z_index_update():
  character.z_index = int(character.position.y)

func flip_sprite():
  $AnimatedSprite2D.flip_h = direction.x > 0

func follow_player(delta: float):
 if player:
  direction = (player.position - character.position).normalized()
  character.position += direction * delta * actor.stats.speed

func apply_knockback(force: Vector2):
 knockback_velocity = force
 knockback_timer = 0.2


# func _on_actor_tree_exited() -> void:
#   get_parent().queue_free()
#   queue_free()


func _on_tree_exited() -> void:
 #get_parent().queue_free()
 queue_free()
