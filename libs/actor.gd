extends CharacterBody2D

class_name Actor

@export var stats: Stats

func _ready():
 stats = stats.duplicate(true)


func take_damage(amount: int) -> void:
 stats.life_points -= amount
 if stats.life_points <= 0:
  die()

func die() -> void:
 queue_free()
