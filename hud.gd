extends CanvasLayer

var player
var elapsed_seconds: int = 0
var score: int

signal get_elapsed_seconds(seconds)
signal is_start_game()

func _ready():
 var config = ConfigFile.new()
 var err = config.load("user://settings.cfg")
 if err == OK:
  score = config.get_value("player", "score", 0)
 else:
  config.set_value("player", "score", 0)
  config.save("user://settings.cfg")
  score = 0

 $Game.visible = false
 $Menu.visible = true

func _process(delta: float) -> void:
 if $Menu.visible == true:
  $Menu/ScoreLabel.text = 'Maior Ponto: ' + str(score)

 if not player:
  $Game/TextureProgressBar.value = 0
  if has_node('/root/Main/Player'):
   player = get_node("/root/Main/Player")
   # conecta o sinal tree_exited do player ao HUD
   player.tree_exited.connect(self._on_player_tree_exited)

  return

 
 $Game/TextureProgressBar.value = player.stats.life_points
 $Game/ScoreValue.text = str(player.score)


func _on_timer_timeout() -> void:
 elapsed_seconds += 1
 var minutes = elapsed_seconds / 60
 var seconds = elapsed_seconds % 60
 $Game/TimerLabel.text = "%02d:%02d" % [minutes, seconds]
 get_elapsed_seconds.emit(elapsed_seconds)

func _on_button_pressed() -> void:
 is_start_game.emit()
 $Game.visible = true
 $Menu.visible = false
 $Game/Timer.start()

func _on_player_tree_exited():
 player = null
 $Game/Timer.stop()
 var totalScore = int($Game/ScoreValue.text) + (elapsed_seconds * 30)

 var config = ConfigFile.new()
 var err = config.load("user://settings.cfg")
 if err == OK:
  score = config.get_value("player", "score", 0)
  if score < totalScore:
   config.set_value("player", "score", totalScore)
   config.save("user://settings.cfg")
   score = totalScore
 else:
  config.set_value("player", "score", totalScore)
  config.save("user://settings.cfg")
  score = totalScore


 var main = get_node('/root/Main')
 for child in main.get_children():
  if child is Actor or child.is_in_group('itens'):
   child.queue_free()

 elapsed_seconds = 0
 $Game.visible = false
 $Menu.visible = true
