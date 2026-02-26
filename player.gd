extends Actor

var score: int = 0

var direction = Vector2.ZERO
var screen_size = Vector2(1200, 680)
var is_attacking = false
var knockback_velocity = Vector2.ZERO
var knockback = Vector2.ZERO
var knockback_timer = 0.0
var cd_damage = 0
var collision
var main

func _ready() -> void:
  $AnimatedSprite2D.play()
  main = get_node("/root/Main")
  
func _process(delta):
  z_index_update()
  runProcess(delta)
  attackProcess()
  take_damage_enemy(delta)
  take_iten()
  

func runProcess(delta: float):
  if is_attacking: return
  direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
  collision = move_and_collide(direction * delta * stats.speed)
  #position += direction * speed * delta
  position.x = clamp(position.x, 0, screen_size.x)
  position.y = clamp(position.y, 0, screen_size.y)

  if direction.length() > 0:
   $AnimatedSprite2D.animation = 'walk'
   if $AnimatedSprite2D.frame == 2 or $AnimatedSprite2D.frame == 5: $WalkSound.play()
  else: $AnimatedSprite2D.animation = 'idle'
  
  if direction.x != 0: $AnimatedSprite2D.scale.x = round(direction.x) # $AnimatedSprite2D.flip_h = direction.x < 0

  if direction.y > 0: $AnimatedSprite2D/Hitbox/VerticalCollision.position.y = 70
  else: $AnimatedSprite2D/Hitbox/VerticalCollision.position.y = -50 # $AnimatedSprite2D.flip_h = direction.x < 0

  return direction

func take_damage_enemy(delta: float):
 if knockback_timer > 0:
  position += knockback * delta
  knockback_timer -= delta
 else:
  knockback = Vector2.ZERO

 if is_cd_damage_timer(delta): return

 if collision:
  var collider = collision.get_collider()
  if not collider: return
  if collider.is_in_group("enemies"):
   cd_damage = 1.5
   flash_damage($AnimatedSprite2D)
   take_damage(collider.actor.stats.attack_value)
   knockback = (position - collider.character.position).normalized() * (stats.speed + 100)
   knockback_timer = 0.2
   main.handle_shake(2.0, 0.2);
   $AttackSound.play()
 

func take_iten():
 if not collision: return
 var collider = collision.get_collider()
 if not collider: return
 if collider.is_in_group('itens'):
   collider.handle_action(self, $AnimatedSprite2D)

func attackProcess():
 if Input.is_action_just_pressed('attack') and not is_attacking:
  is_attacking = true
  

  if direction == Vector2.UP:
   attack_animation('attack_top_1', 'attack_top_2')
  elif direction == Vector2.DOWN:
   attack_animation('attack_bottom_1', 'attack_bottom_2')
  else:
   attack_animation('attack_horizontal_1', 'attack_horizontal_2')

  $AnimatedSprite2D.frame = 0
  $AnimatedSprite2D.play()
  
 if is_attacking:
  var total_frames = $AnimatedSprite2D.sprite_frames.get_frame_count("attack_horizontal_1")

  if $AnimatedSprite2D.frame == 3:
   $AttackSound.play()
   $AnimatedSprite2D/Hitbox.monitoring = true
	
   if direction == Vector2.UP or direction == Vector2.DOWN: $AnimatedSprite2D/Hitbox/VerticalCollision.disabled = false
   else: $AnimatedSprite2D/Hitbox/HorizontalCollision.disabled = false
  else:
   $AnimatedSprite2D/Hitbox/VerticalCollision.disabled = true
   $AnimatedSprite2D/Hitbox/HorizontalCollision.disabled = true
   $AnimatedSprite2D/Hitbox.monitoring = false
  
  if $AnimatedSprite2D.frame == total_frames - 1:
   is_attacking = false

func attack_animation(animation_1: String, animation_2: String):
 var n = randi() % 11
 if n % 2 == 0:
  $AnimatedSprite2D.animation = animation_1
 else:
  $AnimatedSprite2D.animation = animation_2

func flash_damage(animated_sprite: AnimatedSprite2D):
  animated_sprite.modulate = Color(1, .3, .3, .9) # vermelho
  await get_tree().create_timer(0.1).timeout
  animated_sprite.modulate = Color(1, 1, 1) # volta ao normal

func z_index_update():
  z_index = int(position.y)

func is_cd_damage_timer(delta: float) -> bool:
#  if knockback_timer > 0:
#   return false
 if cd_damage > 0:
  $AnimatedSprite2D.modulate.a = 0.5
  
  var time = int(cd_damage * 10)
  
  if time % 2 == 0:
   if $AnimatedSprite2D.modulate.a == 1: $AnimatedSprite2D.modulate.a = 0
   else: $AnimatedSprite2D.modulate.a = 1
	
  cd_damage -= delta
  return true
 
 $AnimatedSprite2D.modulate.a = 1
 return false

func _on_attack_area_2d_body_entered(body: Node2D) -> void:
 if body.is_in_group('enemies'):
  # calcula direção do Player até o inimigo
  var dir = (body.character.position - position).normalized()
  $SlashSound.play()
  # aplica knockback (exemplo: força 200)
  var sprite = body.get_node("AnimatedSprite2D")
  
  body.actor.take_damage(stats.attack_value)

  if body.actor.stats.life_points <= 0:
   score += body.score

   var item_scenes = [
		preload("res://prefabs/AttackItem.tscn"),
		preload("res://prefabs/SpeedPotion.tscn"),
		preload("res://prefabs/CoinItem.tscn"),
		preload("res://prefabs/healthPotion.tscn"),
		null,
	  null,
	  null,
   ]

   var choice = item_scenes[randi() % item_scenes.size()]

   if choice != null: var main_scene = get_tree().get_current_scene(); var item = choice.instantiate(); item.position = body.character.position; main_scene.add_child(item)
  
  await get_tree().process_frame
  
  if not is_instance_valid(body):
   return

  if body.has_method("apply_knockback"):
   flash_damage(sprite)
   main.handle_shake(2.0, 0.1);
   body.apply_knockback(dir * 300)
