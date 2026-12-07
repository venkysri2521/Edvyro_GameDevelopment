extends Node2D
## Game manager for "Bloop's Star Snack".
## Player, stars and spikes are proper scene files instanced here.

const PlayerScene := preload("res://scenes/player.tscn")
const StarScene := preload("res://scenes/star.tscn")
const SpikeScene := preload("res://scenes/spike.tscn")
const BgTexture := preload("res://art/background.png")

var score := 0
var lives := 3
var time_left := 60.0
const TARGET := 10

var playing := true
var _message_expiry := 0.0

var score_label: Label
var lives_label: Label
var time_label: Label
var message_label: Label
var flash_rect: ColorRect


func _ready() -> void:
    add_to_group("game")
    randomize()
    _build_background()
    _build_hud()
    _spawn_player()
    for i in 6:
        _spawn_star()
    for i in 5:
        _spawn_spike()


func _process(delta: float) -> void:
    if _message_expiry != 0.0 and Time.get_ticks_msec() > _message_expiry:
        message_label.text = ""
        _message_expiry = 0.0
    if not playing:
        return
    time_left = maxf(0.0, time_left - delta)
    _update_hud()
    if time_left <= 0.0:
        _game_over("Time is up!")


func _unhandled_input(event: InputEvent) -> void:
    if not playing and event.is_action_pressed("ui_accept"):
        get_tree().reload_current_scene()


# ---------- spawning ----------

func _spawn_player() -> void:
    var player := PlayerScene.instantiate()
    player.add_to_group("player")
    player.position = get_viewport_rect().size / 2.0
    add_child(player)


func _random_pos(margin := 60.0) -> Vector2:
    var rect := get_viewport_rect()
    return Vector2(
        randf_range(margin, rect.size.x - margin),
        randf_range(margin + 20.0, rect.size.y - margin)
    )


func _spawn_star() -> void:
    var star := StarScene.instantiate()
    star.position = _random_pos()
    add_child(star)


func _spawn_spike() -> void:
    var spike := SpikeScene.instantiate()
    # Keep spikes away from the player's spawn point.
    var player := get_tree().get_first_node_in_group("player")
    for attempt in 10:
        var pos := _random_pos()
        if player == null or pos.distance_to(player.position) > 180.0:
            spike.position = pos
            break
    add_child(spike)


# ---------- HUD & feedback ----------

func _build_background() -> void:
    var bg := Sprite2D.new()
    bg.texture = BgTexture
    bg.centered = false
    bg.z_index = -100
    add_child(bg)


func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)

    score_label = Label.new()
    score_label.position = Vector2(12, 8)
    layer.add_child(score_label)

    lives_label = Label.new()
    lives_label.position = Vector2(12, 32)
    layer.add_child(lives_label)

    time_label = Label.new()
    time_label.position = Vector2(get_viewport_rect().size.x - 120.0, 8)
    layer.add_child(time_label)

    message_label = Label.new()
    message_label.position = Vector2(get_viewport_rect().size.x / 2.0 - 220.0, get_viewport_rect().size.y / 2.0 - 60.0)
    message_label.size.x = 440.0
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.add_theme_font_size_override("font_size", 34)
    layer.add_child(message_label)

    flash_rect = ColorRect.new()
    flash_rect.size = get_viewport_rect().size
    flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    flash_rect.modulate.a = 0.0
    layer.add_child(flash_rect)

    _update_hud()
    _show_message("Collect 10 stars!\nArrow keys to move", 2.5)


func _update_hud() -> void:
    score_label.text = "Stars: %d / %d" % [score, TARGET]
    lives_label.text = "Lives: " + "♥".repeat(lives) if lives > 0 else "Lives: —"
    time_label.text = "Time: %d" % int(ceil(time_left))


func _show_message(text: String, duration := 0.9) -> void:
    message_label.text = text
    _message_expiry = Time.get_ticks_msec() + duration * 1000.0


func _flash(color: Color) -> void:
    flash_rect.color = color
    flash_rect.modulate.a = 1.0
    var tween := create_tween()
    tween.tween_property(flash_rect, "modulate:a", 0.0, 0.45)


# ---------- game events ----------

func on_star_collected() -> void:
    if not playing:
        return
    score += 1
    _show_message("+1 ★")
    if score >= TARGET:
        _win()
        return
    # We are inside a physics signal right now, so creating a new Area2D
    # must wait until the flush is over.
    _spawn_star.call_deferred()


func on_player_hit() -> void:
    if not playing:
        return
    var player := get_tree().get_first_node_in_group("player")
    if player != null and player.invulnerable:
        return
    lives -= 1
    _flash(Color(1.0, 0.25, 0.25, 0.4))
    if lives <= 0:
        _game_over("Bloop got pricked!")
    else:
        if player != null:
            player.start_invulnerability(1.5)
        _show_message("Ouch!  -1 ♥", 1.2)
    _update_hud()


func _win() -> void:
    playing = false
    message_label.text = "★ YOU WIN! ★\n\nPress Space to play again"


func _game_over(reason: String) -> void:
    playing = false
    message_label.text = "GAME OVER\n%s\n\nPress Space to try again" % reason
