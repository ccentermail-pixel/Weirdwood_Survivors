extends Node2D

# Weirdwood Survivors — Godot 4 native 2D foundation
const VIEW := Vector2(1280, 720)
const PLAYER_SPEED := 245.0
const ENEMY_CAP := 42
const FONT_COLOR := Color("#ead9a8")
const GOLD := Color("#d7a84f")
const INK := Color("#211b18")

enum Mode { TITLE, PLAY, SHOP, GAMEOVER }
var mode: Mode = Mode.TITLE
var player_pos := Vector2(640, 380)
var player_dir := Vector2.RIGHT
var player_hp := 100.0
var player_xp := 0.0
var xp_need := 35.0
var coins := 0
var night := 1
var elapsed := 0.0
var night_length := 65.0
var spawn_clock := 0.0
var attack_clock := 0.0
var enemies: Array[Dictionary] = []
var drops: Array[Dictionary] = []
var effects: Array[Dictionary] = []
var projectiles: Array[Dictionary] = []
var weapons := {"journal": 1, "blast": 1, "fire": 1, "shock": 1, "chain": 1}
var radius_level := 0
var damage_level := 0
var speed_level := 0
var player_frames: Dictionary = {}
var forest_texture: Texture2D
var shack_texture: Texture2D
var enemy_textures: Array[Texture2D] = []
var gnome_frames: Array = []
var corpses: Array[Dictionary] = []
var fire_clock := 0.0
var shock_clock := 0.0
var anim_time := 0.0
var anim_frame := 0
var moving := false
var hud: CanvasLayer
var ui_root: Control
var title_font: Font
var body_font: Font
var shop_message := "The Shack keeper has new stock."
var hit_flash := 0.0
var next_enemy_id := 1
var pending_levelups := 0
var levelup_open := false

func _ready() -> void:
    randomize()
    forest_texture = load("res://assets/backgrounds/forest.svg") as Texture2D
    shack_texture = load("res://assets/backgrounds/shack_interior.svg") as Texture2D
    _load_player_frames()
    _load_enemy_art()
    _build_ui()
    _show_title()

func _load_player_frames() -> void:
    # The sprite set is split into 4 directions × 4 hand-drawn frames.
    for row in range(4):
        var frames: Array[Texture2D] = []
        for col in range(4):
            var path := "res://assets/sprites/dipper_%d_%d.png" % [row, col]
            var tex := load(path) as Texture2D
            if tex: frames.append(tex)
        player_frames[row] = frames

func _load_enemy_art() -> void:
    # Gnome animation rows: idle, run, spear attack, defeat.
    for row in range(4):
        var frames: Array[Texture2D] = []
        for col in range(4):
            var tex := load("res://assets/enemies/gnome_anim/gnome_%d_%d.png" % [row, col]) as Texture2D
            if tex: frames.append(tex)
        gnome_frames.append(frames)
    for file in ["spear.svg", "mushroom.svg", "wolf.svg", "spirit.svg"]:
        var tex := load("res://assets/enemies/" + file) as Texture2D
        if tex: enemy_textures.append(tex)

func _build_ui() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    ui_root = Control.new()
    ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    ui_root.process_mode = Node.PROCESS_MODE_ALWAYS
    hud.add_child(ui_root)

func _clear_ui() -> void:
    for child in ui_root.get_children(): child.queue_free()

func _panel(parent: Control, rect: Rect2, color := Color(0.10,0.09,0.075,0.96)) -> Panel:
    var p := Panel.new()
    p.position = rect.position; p.size = rect.size
    var sb := StyleBoxFlat.new()
    sb.bg_color = color; sb.border_color = Color("#9c7742")
    sb.set_border_width_all(3); sb.set_corner_radius_all(7)
    sb.shadow_color = Color(0,0,0,0.45); sb.shadow_size = 12
    p.add_theme_stylebox_override("panel", sb)
    parent.add_child(p)
    return p

func _label(parent: Control, text: String, pos: Vector2, size: Vector2, font_size := 22, color := FONT_COLOR, centered := false) -> Label:
    var l := Label.new(); l.text = text; l.position = pos; l.size = size
    l.add_theme_font_size_override("font_size", font_size)
    l.add_theme_color_override("font_color", color)
    l.add_theme_color_override("font_shadow_color", Color(0,0,0,0.9))
    l.add_theme_constant_override("shadow_offset_x", 2); l.add_theme_constant_override("shadow_offset_y", 3)
    if centered: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    parent.add_child(l); return l

func _button(parent: Control, text: String, pos: Vector2, size: Vector2, callback: Callable) -> Button:
    var b := Button.new(); b.text = text; b.position = pos; b.size = size
    b.add_theme_font_size_override("font_size", 22)
    var normal := StyleBoxFlat.new(); normal.bg_color = Color("#51402b"); normal.border_color = GOLD
    normal.set_border_width_all(2); normal.set_corner_radius_all(5)
    var hover := normal.duplicate(); hover.bg_color = Color("#80603a")
    var pressed := normal.duplicate(); pressed.bg_color = Color("#30271e")
    b.add_theme_stylebox_override("normal", normal); b.add_theme_stylebox_override("hover", hover); b.add_theme_stylebox_override("pressed", pressed)
    b.add_theme_color_override("font_color", FONT_COLOR); b.add_theme_color_override("font_hover_color", Color.WHITE)
    b.pressed.connect(callback); parent.add_child(b); return b

func _show_title() -> void:
    mode = Mode.TITLE; _clear_ui()
    var shade := ColorRect.new(); shade.color = Color(0.015,0.025,0.025,0.38); shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); ui_root.add_child(shade)
    _draw_title_backdrop()
    var p := _panel(ui_root, Rect2(350, 105, 580, 510), Color(0.075,0.07,0.055,0.94))
    _label(p, "THE WEIRDWOOD", Vector2(35,34), Vector2(510,65), 47, Color("#e7c77f"), true)
    _label(p, "SURVIVORS", Vector2(35,92), Vector2(510,55), 38, Color("#d9d0ad"), true)
    _label(p, "A NIGHT IN THE UNCHARTED FOREST", Vector2(35,151), Vector2(510,32), 16, Color("#a99b78"), true)
    _button(p, "BEGIN THE NIGHT", Vector2(130,230), Vector2(320,58), _start_game)
    _button(p, "FIELD NOTES / HOW TO PLAY", Vector2(130,305), Vector2(320,48), _show_controls)
    _label(p, "WASD / ARROWS  ·  SURVIVE  ·  FIND THE SHACK", Vector2(45,395), Vector2(490,35), 14, Color("#b6a783"), true)
    _label(p, "An original mystery-cartoon survival adventure", Vector2(45,430), Vector2(490,30), 13, Color("#8f866f"), true)

func _draw_title_backdrop() -> void:
    queue_redraw()

func _show_controls() -> void:
    _clear_ui(); _draw_title_backdrop()
    var p := _panel(ui_root, Rect2(280,115,720,480))
    _label(p,"FIELD NOTES",Vector2(35,25),Vector2(650,55),38,Color("#e7c77f"),true)
    _label(p,"Move with WASD or arrow keys. Your journal attacks automatically.\n\nCollect glowing pages to level up. Defeat the night creatures before dawn.\n\nWhen the forest is clear, return to the Mystery Shack. Spend coins on\nweapon upgrades, damage, movement speed and AREA RADIUS.\n\nRadius upgrades enlarge explosions, fire patches, shockwaves, chain range\nand the distance at which lost pages are pulled toward you.",Vector2(65,105),Vector2(590,255),21)
    _button(p,"BACK",Vector2(235,390),Vector2(250,52),_show_title)

func _start_game() -> void:
    get_tree().paused = false
    pending_levelups = 0
    levelup_open = false
    mode = Mode.PLAY; player_pos = VIEW/2; player_hp = 100; player_xp = 0; xp_need = 35
    elapsed = 0; spawn_clock = 0; attack_clock = 0; enemies.clear(); drops.clear(); effects.clear(); projectiles.clear()
    _show_hud()

func _show_hud() -> void:
    _clear_ui()
    var top := _panel(ui_root, Rect2(18,14,1244,72), Color(0.055,0.065,0.055,0.88))
    _label(top,"NIGHT %02d" % night,Vector2(18,10),Vector2(150,48),25,Color("#e9cb88"))
    _label(top,"HP  %d" % int(player_hp),Vector2(190,12),Vector2(130,44),21,Color("#df8c75"))
    _label(top,"PAGES  %d / %d" % [int(player_xp),int(xp_need)],Vector2(340,12),Vector2(230,44),20)
    _label(top,"COINS  %d" % coins,Vector2(585,12),Vector2(150,44),20,Color("#e5bd62"))
    _label(top,"RADIUS  +%d" % radius_level,Vector2(770,12),Vector2(180,44),20,Color("#a7c5c0"))
    _label(top,"DAWN IN  %02d" % int(max(0,night_length-elapsed)),Vector2(1010,12),Vector2(210,44),20)
    var bar := ColorRect.new(); bar.position=Vector2(18,91); bar.size=Vector2(1244,7); bar.color=Color("#3d3325"); ui_root.add_child(bar)
    var fill := ColorRect.new(); fill.position=Vector2(18,91); fill.size=Vector2(1244*clampf(player_xp/xp_need,0,1),7); fill.color=Color("#d7a84f"); ui_root.add_child(fill)

func _process(delta: float) -> void:
    if mode != Mode.PLAY: queue_redraw(); return
    elapsed += delta; anim_time += delta; hit_flash = maxf(0,hit_flash-delta)
    _update_player(delta); _update_enemies(delta); _update_drops(delta); _update_combat(delta); _update_effects(delta); _update_fire(delta)
    spawn_clock -= delta
    if elapsed < night_length and spawn_clock <= 0 and enemies.size() < ENEMY_CAP:
        _spawn_enemy(); spawn_clock = maxf(0.28, 1.05 - float(night)*0.055)
    if elapsed >= night_length and enemies.is_empty(): _open_shop()
    if player_hp <= 0: _game_over()
    _refresh_hud_values(); queue_redraw()

func _update_player(delta: float) -> void:
    var v := Vector2.ZERO
    v.x = Input.get_axis("ui_left", "ui_right")
    v.y = Input.get_axis("ui_up", "ui_down")
    if Input.is_key_pressed(KEY_A): v.x -= 1
    if Input.is_key_pressed(KEY_D): v.x += 1
    if Input.is_key_pressed(KEY_W): v.y -= 1
    if Input.is_key_pressed(KEY_S): v.y += 1
    moving = v.length_squared() > 0.01
    if moving:
        player_dir = v.normalized(); player_pos += player_dir * (PLAYER_SPEED + speed_level*18) * delta
        if absf(player_dir.x) > absf(player_dir.y): anim_frame = int(anim_time*9.0)%4; player_facing = 1 if player_dir.x>0 else 3
        else: anim_frame = int(anim_time*9.0)%4; player_facing = 2 if player_dir.y>0 else 0
    else: anim_frame = 0
    player_pos.x = clampf(player_pos.x,45,VIEW.x-45); player_pos.y = clampf(player_pos.y,125,VIEW.y-40)

var player_facing := 1

func _spawn_enemy() -> void:
    var side := randi_range(0,3); var pos := Vector2.ZERO
    match side:
        0: pos=Vector2(randf_range(30,VIEW.x-30),112)
        1: pos=Vector2(VIEW.x-25,randf_range(120,VIEW.y-20))
        2: pos=Vector2(randf_range(30,VIEW.x-30),VIEW.y-15)
        _: pos=Vector2(20,randf_range(120,VIEW.y-20))
    var kind := randi_range(0,4)
    var hp := (24.0 + night*5.5) * (1.0 + kind*0.28)
    enemies.append({"id":next_enemy_id,"pos":pos,"hp":hp,"max_hp":hp,"speed":randf_range(48,75)+night*2.4,"kind":kind,"hit":0.0,"phase":randf()*TAU,"attack":0.0,"freeze":0.0,"stun":0.0,"thorn":0.0})
    next_enemy_id += 1

func _update_enemies(delta: float) -> void:
    for i in range(enemies.size()-1,-1,-1):
        var e: Dictionary = enemies[i]
        e.hit = maxf(0.0, float(e.hit) - delta)
        e.freeze = maxf(0.0, float(e.get("freeze", 0.0)) - delta)
        e.stun = maxf(0.0, float(e.get("stun", 0.0)) - delta)
        var to_player: Vector2 = player_pos - e.pos
        var dist := to_player.length()
        # Stunned enemies cannot move or deal contact damage until the timer expires.
        if dist > 1.0 and float(e.stun) <= 0.0:
            var slow := 0.35 if float(e.freeze) > 0.0 else 1.0
            e.pos += to_player / dist * float(e.speed) * slow * delta
        if dist < 42.0 and float(e.stun) <= 0.0 and float(e.attack) <= 0.0:
            player_hp -= 7.0 + night * 0.5
            e.attack = 0.7
            hit_flash = 0.18
        e.attack = maxf(0.0, float(e.attack) - delta)
        enemies[i] = e

func _update_drops(delta: float) -> void:
    var pull_range := 105.0 + radius_level*34.0
    for i in range(drops.size()-1,-1,-1):
        var d: Dictionary = drops[i]; var dist: float = player_pos.distance_to(d.pos)
        if dist < pull_range:
            var dir: Vector2 = (player_pos-d.pos).normalized()
            d.pos += dir*(380.0+maxf(0,pull_range-dist)*2.2)*delta
        if dist < 22:
            if d.type == "xp":
                player_xp += float(d.value)
                while player_xp >= xp_need:
                    player_xp -= xp_need; xp_need *= 1.22; _level_up()
            else: coins += int(d.value)
            drops.remove_at(i)
        else: drops[i]=d

func _update_combat(delta: float) -> void:
    attack_clock -= delta
    if attack_clock <= 0 and not enemies.is_empty():
        attack_clock = maxf(0.24,0.72-damage_level*0.035)
        var target_index := _choose_target()
        if target_index >= 0:
            var target: Dictionary = enemies[target_index]
            var dir: Vector2 = (target.pos-player_pos).normalized()
            projectiles.append({"pos":player_pos+dir*28,"vel":dir*520,"damage":17+damage_level*5,"life":1.0,"radius":radius_level})
            if weapons.chain > 1: _chain_bolt(target_index, 1.0+radius_level*0.25)
    for i in range(projectiles.size()-1,-1,-1):
        var b: Dictionary = projectiles[i]; b.pos += b.vel*delta; b.life-=delta
        var remove: bool = b.life<=0
        for j in range(enemies.size()-1,-1,-1):
            if b.pos.distance_to(enemies[j].pos) < 25:
                # Apply status effects before damage: lethal hits remove the array entry.
                if weapons.journal > 1:
                    enemies[j].freeze = 0.35 + weapons.journal * 0.12
                _damage_enemy(j, float(b.damage), false)
                if weapons.blast>1: _area_blast(b.pos,72+radius_level*18,20+damage_level*3)
                remove=true; break
        if remove: projectiles.remove_at(i)
        else: projectiles[i]=b
    # Shockwave: a timed defensive burst with scalable reach and knockback.
    shock_clock -= delta
    if weapons.shock > 1 and shock_clock <= 0.0:
        shock_clock = maxf(3.2,7.0-weapons.shock*0.35)
        var shock_radius := 105.0 + radius_level*17.0
        effects.append({"type":"shock","pos":player_pos,"radius":shock_radius,"life":0.48,"max":0.48})
        for i in range(enemies.size()-1,-1,-1):
            if enemies[i].pos.distance_to(player_pos) <= shock_radius:
                enemies[i].stun = 0.55 + weapons.shock*0.10
                _damage_enemy(i,13+weapons.shock*5,true)
    # Contact thorns — a distinct close-range defensive aura.
    for i in range(enemies.size()-1,-1,-1):
        if player_pos.distance_to(enemies[i].pos)<48 and weapons.shock>1 and float(enemies[i].get("thorn",0.0))<=0.0:
            enemies[i].thorn = 1.0
            _damage_enemy(i,10+weapons.shock*3,true)
        elif i < enemies.size():
            enemies[i].thorn = maxf(0.0,float(enemies[i].get("thorn",0.0))-delta)

func _choose_target() -> int:
    var best := -1; var best_score := INF
    for i in range(enemies.size()):
        var offset: Vector2 = enemies[i].pos-player_pos
        var dist := offset.length()
        var facing_bias := 0.0
        if moving and dist>0: facing_bias = (1.0-player_dir.dot(offset.normalized()))*105.0
        var score := dist+facing_bias
        if score<best_score: best_score=score; best=i
    return best

func _chain_bolt(first: int, jump_range: float) -> void:
    if first < 0 or first >= enemies.size():
        return
    # Track stable enemy IDs, not array indexes: lethal jumps remove entries and
    # shift every later index in the enemies array.
    var current_id := int(enemies[first].id)
    var used_ids: Array[int] = []
    var previous_pos: Vector2 = enemies[first].pos
    var max_jumps := mini(weapons.chain, enemies.size())
    for jump in range(max_jumps):
        var current_index := -1
        for i in range(enemies.size()):
            if int(enemies[i].id) == current_id:
                current_index = i
                break
        if current_index < 0:
            break
        var target_pos: Vector2 = enemies[current_index].pos
        if jump > 0:
            effects.append({"type":"chain","a":previous_pos,"b":target_pos,"life":0.22,"max":0.22})
        used_ids.append(current_id)
        var chain_damage: float = float(12 + weapons.chain * 5) if jump == 0 else float(10 + weapons.chain * 4)
        _damage_enemy(current_index, chain_damage, false)
        previous_pos = target_pos
        if jump + 1 >= max_jumps:
            break
        var nearest := -1
        var best := (150.0 + jump_range * 40.0) ** 2
        for i in range(enemies.size()):
            var candidate_id := int(enemies[i].id)
            if used_ids.has(candidate_id):
                continue
            var distance_squared := previous_pos.distance_squared_to(enemies[i].pos)
            if distance_squared < best:
                best = distance_squared
                nearest = i
        if nearest < 0:
            break
        current_id = int(enemies[nearest].id)

func _area_blast(at: Vector2, radius: float, damage: float) -> void:
    effects.append({"type":"blast","pos":at,"radius":radius,"life":0.38,"max":0.38})
    for i in range(enemies.size()-1,-1,-1):
        if enemies[i].pos.distance_to(at)<=radius: _damage_enemy(i,damage,true)

func _damage_enemy(index: int, damage: float, push: bool) -> void:
    if index<0 or index>=enemies.size(): return
    var e: Dictionary=enemies[index]; e.hp=float(e.hp)-damage; e.hit=0.14
    effects.append({"type":"hit","pos":e.pos,"life":0.16,"max":0.16,"seed":randf()})
    if push:
        var dir: Vector2=(e.pos-player_pos).normalized()
        e.pos += dir*(55+radius_level*22)
        if weapons.shock>=2: e.stun=0.28
    enemies[index]=e
    if float(e.hp)<=0:
        var pos: Vector2=e.pos; var kind: int=e.kind
        drops.append({"pos":pos+Vector2(randf_range(-12,12),randf_range(-12,12)),"type":"xp","value":8+kind*5})
        if randf()<0.38: drops.append({"pos":pos,"type":"coin","value":1+int(kind==4)*4})
        corpses.append({"pos":pos,"kind":kind,"life":0.55,"max":0.55,"frame":0})
        enemies.remove_at(index)

func _update_fire(delta: float) -> void:
    fire_clock -= delta
    if weapons.fire > 1 and fire_clock <= 0.0:
        fire_clock = maxf(0.75, 2.8 - weapons.fire * 0.22)
        var flame_radius := 42.0 + radius_level * 13.0
        effects.append({"type":"fire","pos":player_pos-player_dir*22,"radius":flame_radius,"life":1.25,"max":1.25,"tick":0.0})
    # Fire patches now deal repeated damage for their full visual lifetime.
    for fx_index in range(effects.size()-1,-1,-1):
        if effects[fx_index].type != "fire":
            continue
        var fire_patch: Dictionary = effects[fx_index]
        fire_patch.tick = float(fire_patch.get("tick", 0.0)) - delta
        if float(fire_patch.tick) <= 0.0:
            fire_patch.tick = 0.35
            for enemy_index in range(enemies.size()-1,-1,-1):
                if enemies[enemy_index].pos.distance_to(fire_patch.pos) <= float(fire_patch.radius):
                    _damage_enemy(enemy_index, 9.0 + weapons.fire*4.0, false)
        effects[fx_index] = fire_patch

func _update_effects(delta: float) -> void:
    for i in range(corpses.size()-1,-1,-1):
        corpses[i].life -= delta
        corpses[i].frame = min(3, int((1.0-float(corpses[i].life)/float(corpses[i].max))*4.0))
        if corpses[i].life <= 0: corpses.remove_at(i)
    for i in range(effects.size()-1,-1,-1):
        effects[i].life-=delta
        if effects[i].life<=0: effects.remove_at(i)

func _level_up() -> void:
    # Queue additional level-ups so several XP thresholds never stack dialogs.
    if levelup_open:
        pending_levelups += 1
        return
    levelup_open = true
    get_tree().paused = true
    var overlay := ColorRect.new()
    overlay.color = Color(0, 0, 0, 0.55)
    overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui_root.add_child(overlay)
    var p := _panel(ui_root, Rect2(390, 210, 500, 300), Color("#171d18", 0.98))
    _label(p, "A NEW FIELD NOTE", Vector2(25, 22), Vector2(450, 48), 31, Color("#e7c77f"), true)
    _button(p, "JOURNAL DAMAGE +", Vector2(75, 100), Vector2(350, 45), _pick_damage)
    _button(p, "AREA RADIUS +", Vector2(75, 160), Vector2(350, 45), _pick_radius)
    _button(p, "QUICKER FOOTWORK +", Vector2(75, 220), Vector2(350, 45), _pick_speed)

func _pick_damage() -> void:
    damage_level += 1
    _close_levelup()

func _pick_radius() -> void:
    radius_level += 1
    _close_levelup()

func _pick_speed() -> void:
    speed_level += 1
    _close_levelup()

func _close_levelup() -> void:
    get_tree().paused = false
    levelup_open = false
    for child in ui_root.get_children():
        if child is Panel and child.size == Vector2(500, 300):
            child.queue_free()
        elif child is ColorRect and child.color.a > 0.5:
            child.queue_free()
    if pending_levelups > 0:
        pending_levelups -= 1
        _level_up()
    else:
        _show_hud()

func _open_shop() -> void:
    if mode==Mode.SHOP: return
    mode=Mode.SHOP; _clear_ui()
    var shade:=ColorRect.new(); shade.color=Color(0.01,0.02,0.015,0.68); shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); ui_root.add_child(shade)
    var p:=_panel(ui_root,Rect2(220,70,840,590),Color("#171a13",0.98))
    _label(p,"MYSTERY SHACK",Vector2(30,18),Vector2(780,58),43,Color("#e6c47e"),true)
    _label(p,"THE NIGHT IS CLEARED. SPEND YOUR FINDINGS.",Vector2(30,76),Vector2(780,30),16,Color("#b5a17b"),true)
    _label(p,"COINS: %d" % coins,Vector2(55,118),Vector2(300,34),22,Color("#e5bd62"))
    var items=[
        ["AREA RADIUS +1","Bigger blasts, fire, shockwaves & chain jumps",18,"radius"],
        ["JOURNAL DAMAGE +1","Stronger direct hits and critical pages",15,"damage"],
        ["QUICKSTEP +1","Move faster between the trees",14,"speed"],
        ["UPGRADE BLAST","More explosive force and a wider burst",22,"blast"],
        ["CHAIN JOURNAL","Add another lightning jump",25,"chain"],
        ["EMBER TRAIL","Wider and longer burning ground",20,"fire"],
        ["FROST NOTES","Longer slows, freezes and stuns",20,"journal"],
        ["THORN GUARD","Damage and repel creatures at close range",18,"shock"]
    ]
    for i in range(items.size()):
        var item:Array=items[i]
        var col := i%2
        var row := int(i/2)
        var x := 38.0+float(col)*390.0
        var y := 160.0+float(row)*86.0
        var card := _panel(p,Rect2(x,y,365,78),Color("#30271e",0.94))
        _label(card,String(item[0]),Vector2(14,7),Vector2(220,27),17,Color("#ead09a"))
        _label(card,String(item[1]),Vector2(14,34),Vector2(230,36),11,Color("#b6a98b"))
        _button(card,"%d G" % int(item[2]),Vector2(255,18),Vector2(94,42),Callable(self,"_buy").bind(String(item[3]),int(item[2])))
    _label(p,shop_message,Vector2(50,510),Vector2(740,28),14,Color("#d7bd7d"),true)
    _button(p,"NEXT NIGHT  →",Vector2(300,542),Vector2(240,48),_next_night)

func _buy(item: String, price: int) -> void:
    if coins<price: shop_message="Not enough coins. The forest keeps its secrets."; _open_shop(); return
    coins-=price
    match item:
        "radius": radius_level+=1
        "damage": damage_level+=1
        "speed": speed_level+=1
        "blast": weapons.blast+=1
        "chain": weapons.chain+=1
        "fire": weapons.fire+=1
        "journal": weapons.journal+=1
        "shock": weapons.shock+=1
    shop_message="Purchased: %s" % item.to_upper(); _open_shop()

func _next_night() -> void:
    night+=1; night_length+=8; _start_game()

func _refresh_hud_values() -> void:
    if mode!=Mode.PLAY: return
    # Refresh only the text nodes, avoiding rebuilding controls every frame.
    var top: Control=ui_root.get_child(0) if ui_root.get_child_count()>0 else null
    if top==null: return
    var labels:=top.find_children("*","Label",true,false)
    if labels.size()>=6:
        (labels[1] as Label).text="HP  %d" % int(player_hp)
        (labels[2] as Label).text="PAGES  %d / %d" % [int(player_xp),int(xp_need)]
        (labels[3] as Label).text="COINS  %d" % coins
        (labels[4] as Label).text="RADIUS  +%d" % radius_level
        (labels[5] as Label).text="DAWN IN  %02d" % int(max(0,night_length-elapsed))

func _game_over() -> void:
    mode=Mode.GAMEOVER; _clear_ui()
    var p:=_panel(ui_root,Rect2(370,190,540,340),Color("#17130f",0.98))
    _label(p,"LOST IN THE WOODS",Vector2(25,38),Vector2(490,60),37,Color("#d78e76"),true)
    _label(p,"You survived %d nights." % night,Vector2(30,125),Vector2(480,40),22,FONT_COLOR,true)
    _button(p,"TRY AGAIN",Vector2(135,220),Vector2(270,55),_reset_run)

func _reset_run() -> void:
    get_tree().paused = false
    pending_levelups = 0
    levelup_open = false
    night = 1
    night_length = 65.0
    coins = 0
    radius_level = 0
    damage_level = 0
    speed_level = 0
    weapons = {"journal":1,"blast":1,"fire":1,"shock":1,"chain":1}
    _show_title()

func _draw() -> void:
    _draw_forest()
    if mode==Mode.TITLE or mode==Mode.GAMEOVER: return
    for d in drops: _draw_drop(d)
    for e in enemies: _draw_enemy(e)
    for corpse in corpses: _draw_corpse(corpse)
    for b in projectiles:
        var shard := PackedVector2Array([b.pos+Vector2(0,-12),b.pos+Vector2(7,-2),b.pos+Vector2(2,12),b.pos+Vector2(-6,3)])
        draw_colored_polygon(shard,Color("#f6d98c"))
        draw_polyline(_closed_points(shard),Color("#fff2c7"),1.5,true)
        draw_line(b.pos+Vector2(-2,2),b.pos+Vector2(2,-3),Color("#9c6840"),1.2)
    for fx in effects: _draw_effect(fx)
    _draw_player()

func _closed_points(points: PackedVector2Array) -> PackedVector2Array:
    var closed := points.duplicate()
    if not closed.is_empty(): closed.append(closed[0])
    return closed

func _draw_forest() -> void:
    if mode == Mode.SHOP and shack_texture:
        draw_texture_rect(shack_texture,Rect2(Vector2.ZERO,VIEW),false)
        return
    if forest_texture:
        draw_texture_rect(forest_texture,Rect2(Vector2.ZERO,VIEW),false)
    else:
        draw_rect(Rect2(Vector2.ZERO,VIEW),Color("#17251e"))
        for i in range(18):
            var x:=float((i*173)%1280); var y:=float(125+(i*97)%590)
            draw_circle(Vector2(x,y),float(85+(i%4)*18),Color(0.24,0.29,0.19,0.10))
        for i in range(34):
            var x:=float((i*197+31)%1280); var y:=float(105+(i*131)%640)
            _draw_tree(Vector2(x,y),0.75+float(i%4)*0.12)
    # Decorative ground litter and a subtle worn footpath.
    var trail := PackedVector2Array([Vector2(410,720),Vector2(470,590),Vector2(590,515),Vector2(710,445),Vector2(680,355),Vector2(740,245),Vector2(850,195)])
    draw_polyline(trail,Color(0.70,0.49,0.28,0.10),70.0,true)
    for i in range(90):
        var x := float((i*83+19)%1280); var y := float(130+(i*149)%580)
        var leaf_color: Color = [Color("#8b7043"),Color("#5b754b"),Color("#a0804d"),Color("#394d3b")][i%4]
        var rot := float(i%7)*0.38
        var v := Vector2(cos(rot)*3.5,sin(rot)*2.0)
        draw_line(Vector2(x,y)-v,Vector2(x,y)+v,Color(leaf_color,0.22),2.0)

func _draw_tree(at: Vector2, scale: float) -> void:
    var trunk:=Rect2(at+Vector2(-7,4)*scale,Vector2(14,55)*scale)
    draw_rect(trunk,Color("#3b3025"))
    var c:=Color("#0d1a17")
    var pts:=PackedVector2Array([at+Vector2(0,-82)*scale,at+Vector2(-38,-18)*scale,at+Vector2(-18,-24)*scale,at+Vector2(-48,5)*scale,at+Vector2(0,-9)*scale,at+Vector2(42,7)*scale,at+Vector2(18,-26)*scale,at+Vector2(38,-24)*scale])
    draw_colored_polygon(pts,c)
    draw_polyline(_closed_points(pts),Color("#344438"),2.0)

func _draw_player() -> void:
    var frames: Array=player_frames.get(player_facing,[])
    if frames.is_empty():
        draw_circle(player_pos,18,Color("#d8a36d")); return
    var tex: Texture2D=frames[anim_frame%frames.size()]
    var idle_bob := sin(anim_time*2.2)*2.0 if not moving else 0.0
    var dest:=Rect2(player_pos-Vector2(49,67)+Vector2(0,idle_bob),Vector2(98,134))
    draw_texture_rect(tex,dest,false)

func _draw_enemy(e: Dictionary) -> void:
    var p: Vector2 = e.pos
    var kind: int = int(e.kind)
    var bob := sin(elapsed * 5.0 + float(e.phase)) * 3.0
    var size := Vector2(76, 86)
    if kind == 3: size = Vector2(100, 78)
    if kind == 0 and not gnome_frames.is_empty():
        var row := 1 if p.distance_to(player_pos) > 48 else 2
        if float(e.get("stun",0)) > 0.0: row = 0
        var frames: Array = gnome_frames[row]
        var frame: int = int(anim_time * (10.0 if row == 1 else 7.0)) % maxi(1,frames.size())
        if not frames.is_empty():
            var texture: Texture2D = frames[frame]
            draw_texture_rect(texture,Rect2(p+Vector2(-43,-54+bob),Vector2(86,108)),false,Color(1.25,0.78,0.62) if float(e.hit)>0 else Color.WHITE)
    else:
        var tex_index := kind-1
        var tex: Texture2D = enemy_textures[tex_index] if tex_index >= 0 and tex_index < enemy_textures.size() else null
        if tex:
            var dest := Rect2(p + Vector2(-size.x/2, -size.y/2 + bob), size)
            draw_texture_rect(tex, dest, false, Color(1.25,0.78,0.62) if float(e.hit)>0 else Color.WHITE)
    var hp_ratio := clampf(float(e.hp)/float(e.max_hp),0,1)
    draw_rect(Rect2(p+Vector2(-19,-size.y/2-8),Vector2(38,4)),Color("#231d18"))
    draw_rect(Rect2(p+Vector2(-19,-size.y/2-8),Vector2(38*hp_ratio,4)),Color("#b95f4c"))

func _draw_corpse(c: Dictionary) -> void:
    var kind := int(c.kind)
    if kind == 0 and not gnome_frames.is_empty():
        var frames: Array = gnome_frames[3]
        if not frames.is_empty():
            var frame := clampi(int(c.frame),0,frames.size()-1)
            var alpha := clampf(float(c.life)/float(c.max),0,1)
            draw_texture_rect(frames[frame],Rect2(c.pos+Vector2(-39,-47),Vector2(78,94)),false,Color(1,1,1,alpha))

func _draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
    var points:=PackedVector2Array()
    for i in range(16):
        var a:=TAU*float(i)/16.0; points.append(center+Vector2(cos(a)*radius.x,sin(a)*radius.y))
    draw_colored_polygon(points,color)

func _draw_drop(d: Dictionary) -> void:
    if d.type=="xp":
        var pts:=PackedVector2Array([d.pos+Vector2(0,-9),d.pos+Vector2(7,0),d.pos+Vector2(0,9),d.pos+Vector2(-7,0)])
        draw_colored_polygon(pts,Color("#8ed8c6")); draw_polyline(_closed_points(pts),Color("#e2fff1"),1.4)
    else:
        draw_circle(d.pos,6,Color("#d9a63d")); draw_circle(d.pos,3,Color("#fff0a4"))

func _draw_effect(fx: Dictionary) -> void:
    var alpha:=clampf(float(fx.life)/float(fx.max),0,1)
    if fx.type=="blast":
        var r:=float(fx.radius)*(1.0-alpha*0.45)
        var burst := PackedVector2Array()
        for n in range(24):
            var a := TAU*float(n)/24.0
            var rr := r*(1.0 if n%2==0 else 0.72)
            burst.append(fx.pos+Vector2(cos(a),sin(a))*rr)
        draw_colored_polygon(burst,Color(1.0,0.38,0.08,0.18*alpha))
        draw_polyline(_closed_points(burst),Color(1.0,0.78,0.35,0.8*alpha),4.0,true)
        var inner := PackedVector2Array()
        for n in range(16):
            var a := TAU*float(n)/16.0
            inner.append(fx.pos+Vector2(cos(a),sin(a))*r*0.48*(1.0 if n%2==0 else 0.62))
        draw_colored_polygon(inner,Color(1.0,0.76,0.28,0.22*alpha))
    elif fx.type=="shock":
        var r := float(fx.radius)*(1.0-alpha*0.5)
        var ring := PackedVector2Array()
        for n in range(32):
            var a := TAU*float(n)/32.0
            ring.append(fx.pos+Vector2(cos(a),sin(a))*r*(1.0 if n%2==0 else 0.93))
        draw_polyline(_closed_points(ring),Color(0.66,0.86,0.75,alpha),7.0,true)
        draw_polyline(_closed_points(ring),Color(0.95,0.91,0.66,0.72*alpha),2.0,true)
    elif fx.type=="chain":
        var delta_vec: Vector2 = fx.b-fx.a
        var perp := delta_vec.normalized().orthogonal()*8.0
        var zig := PackedVector2Array([fx.a,fx.a+delta_vec*0.25+perp,fx.a+delta_vec*0.48-perp,fx.a+delta_vec*0.72+perp*0.65,fx.b])
        draw_polyline(zig,Color(0.36,0.78,1.0,alpha),5.0,true)
        draw_polyline(zig,Color(0.92,1.0,1.0,alpha),1.8,true)
    elif fx.type=="hit":
        for n in range(5):
            var a := TAU*float(n)/5.0 + float(fx.seed)
            var start: Vector2 = fx.pos + Vector2(cos(a),sin(a))*5.0
            var finish: Vector2 = fx.pos + Vector2(cos(a),sin(a))*19.0*(1.0-alpha*0.3)
            draw_line(start,finish,Color(1.0,0.82,0.52,alpha),2.0)
    elif fx.type=="fire":
        var r := float(fx.radius) * (0.9 + 0.1*sin(elapsed*13.0))
        draw_circle(fx.pos,r,Color(0.9,0.22,0.04,0.12*alpha))
        for n in range(15):
            var a := TAU*float(n)/15.0 + elapsed*0.18
            var base: Vector2 = fx.pos + Vector2(cos(a),sin(a))*r*0.68
            var height := 10.0 + 9.0*sin(elapsed*11.0+float(n))
            var tangent := Vector2(-sin(a),cos(a))*6.0
            var tip: Vector2 = base + Vector2(cos(a),sin(a))*height
            var flame := PackedVector2Array([base-tangent,tip,base+tangent])
            draw_colored_polygon(flame,Color(1.0,0.42+0.12*sin(float(n)),0.08,0.72*alpha))
        draw_arc(fx.pos,r*0.72,0,TAU,48,Color(1.0,0.72,0.22,0.38*alpha),2.0)

func _draw_enemy_dummy(): pass
