extends CharacterBody2D

class_name Itens

@export var iten_name = ''
@export_enum("health_cure", "improve_speed", "improve_attack", "get_money")
var type: String
@export var value: int = 0
@export var sprite: Sprite2D
@export var animation: AnimationPlayer
@export var collision: CollisionShape2D

func _ready() -> void:
 animation.current_animation = 'floating'
 animation.play()

func handle_action(player: Actor, animated_sprite: AnimatedSprite2D):
 var stats: Stats = player.stats
 #var player_score: int = player.score

 var audio_player = AudioStreamPlayer.new()

 var ItemEffectScene = preload("res://prefabs/ItemEffect.tscn")
 var effect = ItemEffectScene.instantiate()
	
 effect.object = player
 effect.position = player.position
 var mat = $GPUParticles2D.process_material as ParticleProcessMaterial
 var current_color = mat.color
 effect.obs_color = current_color
 #add_child(effect)

 match type:
  'health_cure':
   stats.life_points += value
   if stats.life_points > 200: stats.life_points = 200
   audio_player.stream = preload("res://assets/sounds/sfx_recover.ogg")
  'improve_speed':
   var sprite_frames = animated_sprite.sprite_frames
   for anim_name in sprite_frames.get_animation_names(): var anim_fps = sprite_frames.get_animation_speed(anim_name); sprite_frames.set_animation_speed(anim_name, anim_fps + 0.5)
   stats.speed += value
   audio_player.stream = preload("res://assets/sounds/sfx_throw.wav")
  'improve_attack':
   stats.attack_value += value
   audio_player.stream = preload("res://assets/sounds/sfx_improve.ogg")
  'get_money':
   player.score += value
   audio_player.stream = preload("res://assets/sounds/sfx_coin.ogg")
  _:
   pass
 
 
 get_tree().root.add_child(audio_player)
 get_tree().root.add_child(effect)
 audio_player.play()
 audio_player.connect("finished", Callable(audio_player, "queue_free"))
 call_deferred('queue_free')
