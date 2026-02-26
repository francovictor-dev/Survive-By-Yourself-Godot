extends Node2D

@export var camera: Camera2D

var player
var shake_intensity = 5.0
var shake_duration = 0.2
var shake_timer = 0.0
var level = 1
var enemies = [preload("res://prefabs/slime.tscn")]

func _ready() -> void:
 var music = preload("res://assets/music/title.mp3")
 $AudioStreamPlayer.stream = music
 $AudioStreamPlayer.play()


func _process(delta: float) -> void:
 if shake_timer > 0:
  shake_timer -= delta
  var offset = Vector2(
   randf_range(-shake_intensity, shake_intensity),
   randf_range(-shake_intensity, shake_intensity)
  )
  camera.position = offset
 else:
  camera.position = Vector2.ZERO
 
 if not player:
  if has_node('/root/Main/Player'):
   player = get_node("/root/Main/Player")
   # conecta o sinal tree_exited do player ao MAIN
   player.tree_exited.connect(self._on_player_tree_exited)

func handle_shake(intensity: float, duration: float) -> void:
 shake_intensity = intensity
 shake_duration = duration
 shake_timer = duration

func _on_hud_get_elapsed_seconds(seconds: int):
 if seconds == 20:
  level = 2;
  enemies.push_back(preload("res://prefabs/zombie.tscn"))
 if seconds == 40:
  level = 3;
  enemies.push_back(preload("res://prefabs/toxic_slime.tscn"))
 if seconds == 60:
  level = 4;
  enemies.push_back(preload("res://prefabs/ghol.tscn"))
 if seconds == 80:
  level = 5;
  enemies.push_back(preload("res://prefabs/ghost.tscn"))
 if seconds == 100:
  level = 6;
  enemies.push_back(preload("res://prefabs/lava_slime.tscn"))


 if seconds % 3 == 0:
  for i in range(enemies.size()):
   if i % 2 == 1: continue
   
   var path = $Path2D/PathFollow2D
   path.progress_ratio = randf()
   var enemies_choice = enemies[randi() % enemies.size()]
   var enemy_scene = enemies_choice
   var enemy = enemy_scene.instantiate()
   enemy.position = path.position
   add_child(enemy)
   if level == 6: path.progress_ratio = randf(); enemies_choice = enemies[randi() % enemies.size()]; enemy_scene = enemies_choice; enemy = enemy_scene.instantiate(); enemy.position = path.position; add_child(enemy)

func _on_hud_is_start_game() -> void:
 var player = preload("res://player.tscn").instantiate()
 player.stats.life_points = 200
 player.stats.attack_value = 25
 player.stats.speed = 100
 player.position = Vector2(600, 340)
 add_child(player)
 var music = preload("res://assets/music/battle.mp3")
 $AudioStreamPlayer.stream = music
 $AudioStreamPlayer.play()

func _on_player_tree_exited():
 enemies = [preload("res://prefabs/slime.tscn")]
 $AudioStreamPlayer.stream = preload("res://assets/music/title.mp3")
 $AudioStreamPlayer.play()
