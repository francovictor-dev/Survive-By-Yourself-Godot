extends Node2D

@export var object: CharacterBody2D
@export var obs_color: Color
var sprite: AnimatedSprite2D
var animation_time = 0

func _ready() -> void:
 sprite = object.get_node("AnimatedSprite2D")
 

func _process(delta: float) -> void:
 if not object: return
 position = object.position
 z_index = object.z_index + 1
 $PlayerParticle.process_material.color = obs_color
 
 if animation_time >= 0 and animation_time <= 2:
  if (int(animation_time * 10)) % 2 == 0:
   sprite.modulate = obs_color
  else:
   sprite.modulate = Color(1, 1, 1, 1)
  animation_time += delta
 else: queue_free()
