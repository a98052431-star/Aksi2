extends Control

const Loc = preload("res://scripts/core/localization.gd")
const Saves = preload("res://scripts/save/save_manager.gd")
const Missions = preload("res://scripts/missions/mission_manager.gd")
const Player = preload("res://scripts/player/player_state.gd")

var loc: AkaiLocalization = Loc.new()
var saves = Saves.new()
var missions = Missions.new()
var player: Player = Player.new()
var screen := "menu"
var held_left := false
var held_right := false
var held_run := false
var world_time := 0.0
var camera_x := 0.0
var message := ""
var message_time := 0.0
var menu_layer: Control
var hud_layer: Control
var title_label: Label
var objective_label: Label
var health_bar: ProgressBar
var stamina_bar: ProgressBar
var action_buttons: Array[Button] = []
var menu_buttons: Array[Button] = []
var settings_volume: HSlider
var graphics_option := "medium"

const INK := Color("#090909")
const RED := Color("#B51220")
const PAPER := Color("#E8DFCF")
const MUTED := Color("#A59A8C")
const NIGHT := Color("#17191b")
const MENU_ART := preload("res://assets/backgrounds/akai_main_menu.webp")
const RIDE_ART := preload("res://assets/backgrounds/autumn_mist_ride.webp")
const CASTLE_ART := preload("res://assets/backgrounds/mistbound_castle_ride.webp")
const GAMEPLAY_TRACKS := [
 "res://assets/music/suzume_theme.mp3",
 "res://assets/music/way_of_samurai_vocal_alt.mp3",
 "res://assets/music/way_of_samurai_instrumental.mp3"
]
var music_player: AudioStreamPlayer
var ambient_player: AudioStreamPlayer
var shout_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var water_player: AudioStreamPlayer
var step_clock := 0.0
var enemy_voice_timer := 32.0
var gameplay_track_index := -1


func _ready() -> void:
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 saves.load_game()
 loc.set_language(str(saves.data.get("language", "en")))
 graphics_option = str(saves.data.get("graphics", "medium"))
 player.position.x = float(saves.data.get("x", 300.0))
 player.riding = bool(saves.data.get("horse", false))
 _setup_audio()
 _build_menu()
 set_process(true)

func _process(delta: float) -> void:
 world_time += delta
 if message_time > 0.0:
  message_time -= delta
  if message_time <= 0.0: message = ""
 if screen == "game":
  _update_player(delta)
  if absf(player.velocity.x) > 35.0 and player.on_ground:
   step_clock -= delta
   if step_clock <= 0.0:
    _play_sfx("res://assets/sfx/footstep.wav", -19.0 if not player.riding else -15.0)
    step_clock = 0.34 if not player.riding else 0.24
  enemy_voice_timer -= delta
  if enemy_voice_timer <= 0.0:
   if randf() < 0.42 and is_instance_valid(shout_player):
    shout_player.play()
   enemy_voice_timer = randf_range(28.0, 52.0)
 queue_redraw()

func _update_player(delta: float) -> void:
 var direction := float(int(held_right) - int(held_left))
 var speed := 250.0 if not player.riding else 390.0
 if held_run and not player.riding and player.stamina > 0.0:
  speed = 360.0
  player.stamina = maxf(0.0, player.stamina - 24.0 * delta)
 else:
  player.stamina = minf(100.0, player.stamina + 13.0 * delta)
 player.velocity.x = move_toward(player.velocity.x, direction * speed, 1400.0 * delta)
 if direction != 0.0: player.facing = signf(direction)
 player.position.x += player.velocity.x * delta
 player.position.x = clampf(player.position.x, 90.0, 3000.0)
 player.velocity.y += 1100.0 * delta
 player.position.y += player.velocity.y * delta
 if player.position.y >= 520.0:
  player.position.y = 520.0
  player.velocity.y = 0.0
  player.on_ground = true
 else: player.on_ground = false
 player.action_flash = maxf(0.0, player.action_flash - delta)
 camera_x = lerpf(camera_x, clampf(player.position.x - size.x * 0.43, 0.0, 1900.0), minf(1.0, delta * 3.5))
 if is_instance_valid(objective_label): objective_label.text = loc.translate("objective") + "   ·   " + str(missions.current().progress) + "/" + str(missions.current().objective_count)
 if is_instance_valid(health_bar): health_bar.value = player.health
 if is_instance_valid(stamina_bar): stamina_bar.value = player.stamina

func _draw() -> void:
 var w := size.x
 var h := size.y
 draw_rect(Rect2(Vector2.ZERO, size), Color("#252629"))
 if screen == "game":
  _draw_world(w, h)
 else:
  _draw_menu_art(w, h)

func _draw_menu_art(w: float, h: float) -> void:
 draw_texture_rect(MENU_ART, Rect2(Vector2.ZERO, Vector2(w,h)), false)
 # Soft vignette keeps menu typography readable over the supplied key art.
 draw_rect(Rect2(Vector2.ZERO, Vector2(w,h)), Color(0.02,0.015,0.012,0.12))
 return
 draw_rect(Rect2(Vector2.ZERO, Vector2(w,h)), Color("#181a1d"))
 draw_circle(Vector2(w*0.72,h*0.30), minf(w,h)*0.17, Color("#A52A2A"))
 draw_circle(Vector2(w*0.72,h*0.30), minf(w,h)*0.145, Color("#B51220"))
 # Distant layered ink mountains
 var shift := sin(world_time*0.12)*8.0
 draw_colored_polygon(PackedVector2Array([Vector2(0,h*.61),Vector2(w*.14,h*.39+shift),Vector2(w*.28,h*.55),Vector2(w*.46,h*.32),Vector2(w*.68,h*.58),Vector2(w*.85,h*.37),Vector2(w,h*.56),Vector2(w,h),Vector2(0,h)]), Color("#333538"))
 draw_colored_polygon(PackedVector2Array([Vector2(0,h*.72),Vector2(w*.2,h*.53),Vector2(w*.36,h*.66),Vector2(w*.55,h*.48),Vector2(w*.78,h*.68),Vector2(w,h*.51),Vector2(w,h),Vector2(0,h)]), Color("#202225"))
 # Pagoda silhouette
 var px := w*.70; var py := h*.53
 for i in range(3):
  var yy := py - i*43.0
  var ww := 112.0 - i*24.0
  draw_colored_polygon(PackedVector2Array([Vector2(px-ww,yy),Vector2(px,yy-20),Vector2(px+ww,yy),Vector2(px+ww-15,yy+9),Vector2(px-ww+15,yy+9)]), INK)
  draw_rect(Rect2(px-ww*.58,yy+8,ww*1.16,43-i*7), Color("#101112"))
 draw_rect(Rect2(px-4,py-142,8,28), RED)
 # foreground tree and brush-like trunks
 for i in range(8):
  var tx := fposmod(i*193.0 + sin(world_time*.25+i)*18.0, w+120.0)-40.0
  draw_line(Vector2(tx,h),Vector2(tx+20,h*.48),Color("#0b0c0d"),8.0)
  for j in range(4):
   var ly := h*.48+j*25.0
   draw_line(Vector2(tx+15,ly),Vector2(tx-30-j*4,ly-22),Color("#101112"),4.0)
 # floating red leaves
 for i in range(18):
  var x := fposmod(i*113.0 + world_time*(12.0+i%4*4.0), w+40.0)
  var y := fposmod(i*71.0 + world_time*(9.0+i%3*3.0), h*.83)
  draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+8,y+4),Vector2(x+3,y+11),Vector2(x-5,y+7)]), Color(0.71,0.07,0.13,0.82))
 draw_rect(Rect2(0,h*.84,w,h*.16), Color(0.02,0.02,0.02,0.45))

func _draw_world(w: float, h: float) -> void:
 var offset := camera_x
 var ride_texture: Texture2D = RIDE_ART if int(camera_x / 1100.0) % 2 == 0 else CASTLE_ART
 draw_texture_rect(ride_texture, Rect2(Vector2.ZERO, Vector2(w,h)), false)
 # Keep the painted reference artwork as the world plate; the player and HUD remain live.
 _draw_world_actor(w, h)
 return
 draw_rect(Rect2(Vector2.ZERO,Vector2(w,h)), Color("#31383b"))
 draw_circle(Vector2(w*.78,h*.22),88,Color("#B51220"))
 # Mountain ranges with parallax
 for layer in range(3):
  var factor := 0.18 + layer*0.19
  var base := h*(.55+layer*.075)
  var pts := PackedVector2Array([Vector2(0,h),Vector2(0,base)])
  for i in range(9):
   var x := i*w/8.0
   var peak := base - float((i*37+layer*19)%90) - 30.0
   pts.append(Vector2(x,peak))
  pts.append(Vector2(w,h));
  draw_colored_polygon(pts, [Color("#596064"),Color("#41484c"),Color("#292e32")][layer])
 # distant temple
 var temple_x := w*.72 - fposmod(offset*.18, w*.22)
 for floor_i in range(3):
  var y := h*.50-floor_i*31
  var tw := 92.0-floor_i*19
  draw_colored_polygon(PackedVector2Array([Vector2(temple_x-tw,y),Vector2(temple_x,y-19),Vector2(temple_x+tw,y),Vector2(temple_x+tw-10,y+8),Vector2(temple_x-tw+10,y+8)]),INK)
  draw_rect(Rect2(temple_x-tw*.55,y+8,tw*1.1,31),Color("#181a1b"))
 # bridge
 draw_line(Vector2(w*.35,h*.72),Vector2(w*.73,h*.72),Color("#141516"),8)
 draw_line(Vector2(w*.35,h*.72),Vector2(w*.73,h*.72),Color("#8a7764"),2)
 for i in range(11):
  var bx := w*.35+i*w*.038
  draw_line(Vector2(bx,h*.72),Vector2(bx,h*.65),Color("#151617"),3)
 # foreground bamboo and ground
 draw_rect(Rect2(0,h*.75,w,h*.25),Color("#171a19"))
 for i in range(17):
  var x := fposmod(i*157.0-offset*.72,w+100.0)-50.0
  draw_line(Vector2(x,h*.78),Vector2(x+sin(i)*8,h*.27+(i%4)*22),Color("#101313"),5)
  for j in range(4):
   var yy := h*.36+j*34+(i%3)*8
   draw_line(Vector2(x,yy),Vector2(x-28,yy-17),Color("#171d1b"),4)
 # road brush marks
 for i in range(22):
  var rx := fposmod(i*83.0-offset,w+60.0)-30.0
  draw_line(Vector2(rx,h*.83+(i%3)*17),Vector2(rx+40,h*.82+(i%3)*17),Color("#514b43"),1.5)
 # shrine lantern
 var lx := w*.83 - fposmod(offset*.45,w*.35)
 draw_rect(Rect2(lx-8,h*.62,16,38),INK)
 draw_rect(Rect2(lx-14,h*.61,28,7),RED)
 draw_circle(Vector2(lx,h*.64),5,Color("#d9a66d"))
 # player and horse
 var sx: float = player.position.x-camera_x
 if player.riding: _draw_horse(Vector2(sx,player.position.y))
 _draw_player(Vector2(sx,player.position.y), player.riding)
 # leaves in foreground
 for i in range(12):
  var x := fposmod(i*127.0+world_time*19.0,w)
  var y := fposmod(i*57.0+world_time*14.0,h*.7)
  draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+7,y+3),Vector2(x+2,y+10),Vector2(x-5,y+6)]),RED)

func _draw_player(p: Vector2, mounted: bool) -> void:
 var bob := sin(world_time*8.0)*2.0 if absf(player.velocity.x)>10 else sin(world_time*2.0)*1.5
 var base := p + Vector2(0,bob)
 draw_ellipse(base+Vector2(0,-10),Vector2(17,8),Color(0,0,0,.28))
 draw_colored_polygon(PackedVector2Array([base+Vector2(-13,-56),base+Vector2(13,-56),base+Vector2(17,-18),base+Vector2(-17,-18)]),Color("#252326"))
 draw_colored_polygon(PackedVector2Array([base+Vector2(-13,-55),base+Vector2(0,-64),base+Vector2(14,-54),base+Vector2(10,-19),base+Vector2(-12,-19)]),Color("#4a2025"))
 draw_circle(base+Vector2(0,-72),11,Color("#c49c7d"))
 draw_colored_polygon(PackedVector2Array([base+Vector2(-11,-76),base+Vector2(-4,-91),base+Vector2(11,-84),base+Vector2(13,-72),base+Vector2(-5,-78)]),INK)
 draw_line(base+Vector2(-5,-18),base+Vector2(-10,0),INK,7)
 draw_line(base+Vector2(7,-18),base+Vector2(12,0),INK,7)
 draw_line(base+Vector2(12,-49),base+Vector2(22,-34),Color("#bda58b"),4)
 if player.action_flash>0: draw_arc(base+Vector2(0,-42),38, -1.1,1.1,18,RED,3)

func _draw_horse(p: Vector2) -> void:
 var sway := sin(world_time*5.0)*3.0
 draw_ellipse(p+Vector2(0,-3),Vector2(42,10),Color(0,0,0,.28))
 draw_colored_polygon(PackedVector2Array([p+Vector2(-35,-38+sway),p+Vector2(20,-48-sway),p+Vector2(40,-28),p+Vector2(20,-9),p+Vector2(-31,-12)]),Color("#292322"))
 draw_colored_polygon(PackedVector2Array([p+Vector2(19,-44),p+Vector2(37,-67),p+Vector2(50,-61),p+Vector2(44,-35),p+Vector2(24,-27)]),Color("#302625"))
 for leg in [-1,1]:
  draw_line(p+Vector2(leg*19,-15),p+Vector2(leg*23+sin(world_time*6)*3,0),Color("#171515"),6)
 draw_line(p+Vector2(-31,-35),p+Vector2(-47,-51),Color("#161313"),5)
 draw_line(p+Vector2(40,-62),p+Vector2(48,-72),Color("#171313"),3)

func draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
 var points := PackedVector2Array()
 for i in range(20):
  var a := TAU*float(i)/20.0
  points.append(center+Vector2(cos(a)*radius.x,sin(a)*radius.y))
 draw_colored_polygon(points,color)

func _clear_ui() -> void:
 for child in get_children():
  if child is Control: child.queue_free()
 menu_buttons.clear(); action_buttons.clear()
 menu_layer = null; hud_layer = null

func _make_label(parent: Control, text_value: String, x: float, y: float, width: float, height: float, font_size: int, color: Color=PAPER, centered: bool=false) -> Label:
 var label := Label.new()
 label.text = text_value
 label.layout_direction = Control.LAYOUT_DIRECTION_RTL if loc.language == "fa" else Control.LAYOUT_DIRECTION_LTR
 label.position = Vector2(x,y)
 label.size = Vector2(width,height)
 label.add_theme_font_size_override("font_size",font_size)
 label.add_theme_color_override("font_color",color)
 label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT
 label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 parent.add_child(label)
 return label

func _make_button(parent: Control, text_value: String, x: float, y: float, width: float, height: float, callback: Callable, font_size: int=17) -> Button:
 var b := Button.new()
 b.text = text_value
 b.layout_direction = Control.LAYOUT_DIRECTION_RTL if loc.language == "fa" else Control.LAYOUT_DIRECTION_LTR
 b.position = Vector2(x,y)
 b.size = Vector2(width,height)
 b.add_theme_font_size_override("font_size",font_size)
 b.add_theme_color_override("font_color",PAPER)
 b.add_theme_color_override("font_hover_color",Color.WHITE)
 b.add_theme_color_override("font_pressed_color",Color.WHITE)
 b.add_theme_stylebox_override("normal",_stylebox(Color(0.035,0.035,0.035,.72),Color("#5b5148")))
 b.add_theme_stylebox_override("hover",_stylebox(Color("#4b171d"),RED))
 b.add_theme_stylebox_override("pressed",_stylebox(RED,RED))
 b.focus_mode = Control.FOCUS_ALL
 b.pressed.connect(callback)
 parent.add_child(b)
 return b

func _stylebox(bg: Color, border_color: Color) -> StyleBoxFlat:
 var s := StyleBoxFlat.new()
 s.bg_color=bg; s.border_color=border_color; s.set_border_width_all(1); s.content_margin_left=10; s.content_margin_right=10; s.corner_radius_top_left=2; s.corner_radius_top_right=2; s.corner_radius_bottom_left=2; s.corner_radius_bottom_right=2
 return s



func _setup_audio() -> void:
 music_player = AudioStreamPlayer.new()
 music_player.bus = "Master"
 add_child(music_player)
 music_player.finished.connect(_on_music_finished)
 ambient_player = AudioStreamPlayer.new()
 ambient_player.stream = load("res://assets/sfx/bamboo_wind.wav")
 ambient_player.volume_db = -20.0
 add_child(ambient_player)
 if ambient_player.stream is AudioStreamWAV:
  ambient_player.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
 ambient_player.play()
 water_player = AudioStreamPlayer.new()
 water_player.stream = load("res://assets/sfx/river_ambience.wav")
 water_player.volume_db = -25.0
 if water_player.stream is AudioStreamWAV:
  water_player.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
 add_child(water_player)
 water_player.play()
 shout_player = AudioStreamPlayer.new()
 shout_player.stream = load("res://assets/music/enemy_shout.mp3")
 shout_player.volume_db = -7.0
 add_child(shout_player)
 sfx_player = AudioStreamPlayer.new()
 sfx_player.volume_db = -12.0
 add_child(sfx_player)

func _play_menu_music() -> void:
 if not is_instance_valid(music_player): return
 var menu_track: AudioStream = load("res://assets/music/way_of_samurai_vocal_menu.mp3")
 if music_player.stream != menu_track or not music_player.playing:
  music_player.stream = menu_track
  music_player.volume_db = -10.0
  music_player.play()

func _play_game_music() -> void:
 if not is_instance_valid(music_player): return
 gameplay_track_index = randi_range(0, GAMEPLAY_TRACKS.size()-1)
 music_player.stream = load(GAMEPLAY_TRACKS[gameplay_track_index])
 music_player.volume_db = -13.0
 music_player.play()

func _on_music_finished() -> void:
 if screen == "game":
  _play_game_music()
 elif screen == "menu":
  _play_menu_music()

func _play_sfx(path: String, volume: float = -10.0) -> void:
 if not is_instance_valid(sfx_player): return
 sfx_player.stream = load(path)
 sfx_player.volume_db = volume
 sfx_player.play()

func _build_menu() -> void:
 screen="menu"; _clear_ui()
 _play_menu_music()
 var w:=size.x; var h:=size.y
 var panel:=Panel.new(); panel.position=Vector2(w*.055,h*.11); panel.size=Vector2(w*.38,h*.78); panel.add_theme_stylebox_override("panel",_stylebox(Color(0.035,0.035,0.035,.78),Color("#5c5047"))); add_child(panel)
 _make_label(self,"赤い影",w*.085,h*.15,w*.30,48,25,RED,true)
 _make_label(self,"AKAI",w*.085,h*.22,w*.30,75,54,PAPER,true)
 _make_label(self,"THE LAST SHADOW",w*.085,h*.31,w*.30,35,18,MUTED,true)
 _make_label(self,loc.translate("intro"),w*.09,h*.40,w*.29,58,14,PAPER,true)
 var labels=[loc.translate("new"),loc.translate("continue"),loc.translate("characters"),loc.translate("map"),loc.translate("settings"),loc.translate("credits")]
 var callbacks=[_start_game,_continue_game,_show_characters,_show_map,_show_settings,_show_credits]
 for i in range(labels.size()):
  var b:=_make_button(self,labels[i],w*.12,h*.51+i*48,w*.25,39,callbacks[i],15)
  menu_buttons.append(b)
 _make_label(self,"VER 0.1.0  ·  A PAINTED JOURNEY",w*.08,h*.90,w*.32,22,10,MUTED,true)

func _start_game() -> void:
 player.position=Vector2(300,520); player.health=100; player.stamina=100; player.riding=false
 missions = Missions.new()
 saves.data.progress=0; saves.data.mission_done=false; _enter_game()

func _continue_game() -> void:
 player.position.x=float(saves.data.get("x",300.0)); player.riding=bool(saves.data.get("horse",false)); _enter_game()
func _enter_game() -> void:
 screen="game"; _clear_ui(); _play_game_music(); _build_hud(); _toast(loc.translate("start"))

func _build_hud() -> void:
 var top:=Control.new(); top.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(top); hud_layer=top
 _make_label(top,"AKAI  /  KITSUNE PASS",24,12,300,28,13,PAPER)
 objective_label=_make_label(top,loc.translate("objective"),24,42,430,28,15,PAPER)
 health_bar=ProgressBar.new(); health_bar.position=Vector2(24,78); health_bar.size=Vector2(155,9); health_bar.max_value=100; health_bar.value=player.health; health_bar.show_percentage=false; health_bar.add_theme_stylebox_override("fill",_stylebox(RED,RED)); top.add_child(health_bar)
 stamina_bar=ProgressBar.new(); stamina_bar.position=Vector2(24,92); stamina_bar.size=Vector2(155,7); stamina_bar.max_value=100; stamina_bar.value=player.stamina; stamina_bar.show_percentage=false; stamina_bar.add_theme_stylebox_override("fill",_stylebox(Color("#c4a879"),Color("#c4a879"))); top.add_child(stamina_bar)
 _make_button(top,"Ⅱ",size.x-66,16,44,40,_pause_game,19)
 var left:=_make_button(top,"◀",24,size.y-105,72,65,func(): _set_left(),22); left.button_down.connect(func(): held_left=true); left.button_up.connect(func(): held_left=false)
 var right:=_make_button(top,"▶",102,size.y-105,72,65,func(): _set_right(),22); right.button_down.connect(func(): held_right=true); right.button_up.connect(func(): held_right=false)
 var run:=_make_button(top,"RUN",24,size.y-174,150,54,func(): _toast("RUN"),12); run.button_down.connect(func(): held_run=true); run.button_up.connect(func(): held_run=false)
 _make_action(top,loc.translate("jump"),size.x-100,size.y-100,76,58,_jump)
 _make_action(top,loc.translate("dodge"),size.x-190,size.y-70,76,54,_dodge)
 _make_action(top,loc.translate("strike"),size.x-100,size.y-174,76,58,_strike)
 _make_action(top,loc.translate("interact"),size.x-280,size.y-70,82,54,_interact)
 _make_action(top,loc.translate("mount"),size.x-280,size.y-136,120,48,_toggle_horse)

func _set_left(): held_left=true
func _set_right(): held_right=true
func _make_action(parent: Control, caption: String, x: float,y: float,w: float,h: float, action: Callable) -> void:
 var b:=_make_button(parent,caption,x,y,w,h,action,12); action_buttons.append(b)

func _jump() -> void:
 if player.on_ground:
  player.velocity.y=-470.0; player.on_ground=false
func _dodge() -> void:
 if player.stamina>=18:
  player.stamina-=18; player.position.x+=player.facing*72; player.action_flash=.22
func _strike() -> void:
 if player.stamina>=10:
  player.stamina-=10; player.action_flash=.32; _toast("A measured counter")
func _toggle_horse() -> void:
 player.riding=!player.riding; saves.data.horse=player.riding; _toast("Horse mounted" if player.riding else "On foot")
func _interact() -> void:
 if missions.advance():
  _toast(loc.translate("complete")); saves.data.mission_done=true
 else: _toast("Shrine clue  ·  %d / %d" % [missions.current().progress,missions.current().objective_count])
 saves.data.progress=missions.current().progress; _save()
func _pause_game() -> void:
 screen="pause"; _clear_ui(); _make_label(self,loc.translate("pause"),size.x*.25,size.y*.25,size.x*.5,70,38,PAPER,true)
 _make_button(self,loc.translate("resume"),size.x*.36,size.y*.43,size.x*.28,52,_enter_game,18)
 _make_button(self,loc.translate("settings"),size.x*.36,size.y*.53,size.x*.28,52,_show_settings,18)
 _make_button(self,loc.translate("back"),size.x*.36,size.y*.63,size.x*.28,52,_build_menu,18)
 _save()

func _show_characters() -> void:
 screen="characters"; _clear_ui()
 _make_label(self,loc.translate("characters"),size.x*.2,size.y*.12,size.x*.6,55,34,PAPER,true)
 _make_label(self,"AKIRA  ·  THE WANDERER",size.x*.2,size.y*.31,size.x*.6,40,22,RED,true)
 _make_label(self,"A quiet guardian carrying the memory of a fallen province.\nA balanced traveller: steady, observant, and resolute.",size.x*.25,size.y*.40,size.x*.5,80,16,PAPER,true)
 _make_button(self,loc.translate("start"),size.x*.36,size.y*.62,size.x*.28,52,_start_game,18)
 _make_button(self,loc.translate("back"),size.x*.36,size.y*.72,size.x*.28,48,_build_menu,16)

func _show_map() -> void:
 screen="map"; _clear_ui()
 _make_label(self,loc.translate("map"),size.x*.2,size.y*.07,size.x*.6,48,32,PAPER,true)
 _make_label(self,loc.translate("map_desc"),size.x*.2,size.y*.15,size.x*.6,40,15,MUTED,true)
 var names=["01  KITSUNE VILLAGE","02  SILENT BRIDGE","03  BAMBOO VEIL","04  FORGOTTEN SHRINE"]
 for i in range(names.size()):
  _make_button(self,names[i],size.x*.28,size.y*.28+i*61,size.x*.44,48,func(): _start_game() if i==0 else _toast("Region not yet discovered"),14)
 _make_button(self,loc.translate("back"),size.x*.38,size.y*.82,size.x*.24,46,_build_menu,16)

func _show_settings() -> void:
 screen="settings"; _clear_ui()
 _make_label(self,loc.translate("settings"),size.x*.2,size.y*.08,size.x*.6,55,34,PAPER,true)
 _make_label(self,loc.translate("language"),size.x*.25,size.y*.25,size.x*.22,35,17,PAPER)
 _make_button(self,"ENGLISH",size.x*.49,size.y*.23,130,42,func(): _set_language("en"),13)
 _make_button(self,"فارسی",size.x*.63,size.y*.23,110,42,func(): _set_language("fa"),13)
 _make_button(self,"日本語",size.x*.75,size.y*.23,110,42,func(): _set_language("ja"),13)
 _make_label(self,loc.translate("audio"),size.x*.25,size.y*.39,size.x*.22,35,17,PAPER)
 settings_volume=HSlider.new(); settings_volume.position=Vector2(size.x*.49,size.y*.40); settings_volume.size=Vector2(size.x*.32,28); settings_volume.min_value=0; settings_volume.max_value=1; settings_volume.step=.05; settings_volume.value=float(saves.data.get("master_volume",.8)); settings_volume.value_changed.connect(func(v): saves.data.master_volume=v; _save()); add_child(settings_volume)
 _make_label(self,loc.translate("graphics"),size.x*.25,size.y*.53,size.x*.22,35,17,PAPER)
 _make_button(self,loc.translate("low"),size.x*.49,size.y*.51,90,42,func(): _set_graphics("low"),13)
 _make_button(self,loc.translate("medium"),size.x*.59,size.y*.51,110,42,func(): _set_graphics("medium"),13)
 _make_button(self,loc.translate("high"),size.x*.71,size.y*.51,90,42,func(): _set_graphics("high"),13)
 _make_button(self,loc.translate("back"),size.x*.38,size.y*.72,size.x*.24,48,_build_menu,16)

func _set_language(code: String) -> void:
 loc.set_language(code); saves.data.language=code; _save(); _show_settings()
func _set_graphics(value: String) -> void:
 graphics_option=value; saves.data.graphics=value; _save(); _toast("Graphics: "+value)
func _show_credits() -> void:
 screen="credits"; _clear_ui()
 _make_label(self,loc.translate("credits"),size.x*.2,size.y*.2,size.x*.6,55,34,PAPER,true)
 _make_label(self,loc.translate("credits_desc"),size.x*.25,size.y*.36,size.x*.5,100,17,PAPER,true)
 _make_button(self,loc.translate("back"),size.x*.38,size.y*.62,size.x*.24,48,_build_menu,16)
func _toast(text_value: String) -> void:
 message=text_value; message_time=2.0
func _save() -> void:
 saves.data.x=player.position.x; saves.data.horse=player.riding; saves.save_game()

func _notification(what: int) -> void:
 if what==NOTIFICATION_APPLICATION_PAUSED:
  _save()
  if screen=="game": _pause_game()
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT: _save()

func _unhandled_key_input(event: InputEvent) -> void:
 if event is InputEventKey and event.pressed and not event.echo:
  match event.keycode:
   KEY_ESCAPE, KEY_BACK: if screen=="game": _pause_game()
   KEY_A, KEY_LEFT: held_left=true
   KEY_D, KEY_RIGHT: held_right=true
   KEY_SPACE: _jump()
   KEY_E: _interact()
   KEY_SHIFT: held_run=true
 if event is InputEventKey and not event.pressed:
  if event.keycode in [KEY_A,KEY_LEFT]: held_left=false
  if event.keycode in [KEY_D,KEY_RIGHT]: held_right=false
  if event.keycode==KEY_SHIFT: held_run=false

func _notification_resized() -> void:
 if is_node_ready():
  if screen=="menu": _build_menu()
  elif screen=="game": _enter_game()


func _draw_world_actor(w: float, h: float) -> void:
 var px: float = player.position.x - camera_x
 var py := h * 0.73
 # Stylized live player silhouette layered over the supplied environment art.
 if player.riding:
  draw_ellipse(Vector2(px, py+16), Vector2(48,18), Color("#171414"))
  draw_line(Vector2(px-20,py),Vector2(px+26,py-4),Color("#100f10"),7)
  draw_line(Vector2(px+4,py-8),Vector2(px+12,py-44),Color("#090909"),8)
  draw_line(Vector2(px+10,py-40),Vector2(px+31,py-28),Color("#8f1720"),8)
 else:
  draw_line(Vector2(px,py-4),Vector2(px,py-53),Color("#090909"),15)
  draw_line(Vector2(px,py-48),Vector2(px+player.facing*19,py-29),Color("#111111"),8)
  draw_line(Vector2(px,py-45),Vector2(px-player.facing*17,py-25),Color("#8f1720"),8)
  draw_line(Vector2(px,py-4),Vector2(px-10,py+18),Color("#090909"),7)
  draw_line(Vector2(px,py-4),Vector2(px+11,py+18),Color("#090909"),7)
 draw_circle(Vector2(px,py-65),9,Color("#090909"))
 draw_line(Vector2(px+player.facing*4,py-30),Vector2(px+player.facing*35,py-18),Color("#c4b8a6"),3)

func draw_ellipse_placeholder(center: Vector2, radius: Vector2, color: Color) -> void:
 draw_colored_polygon(PackedVector2Array([
  center+Vector2(-radius.x,0), center+Vector2(-radius.x*.7,-radius.y*.7),
  center+Vector2(0,-radius.y), center+Vector2(radius.x*.7,-radius.y*.7),
  center+Vector2(radius.x,0), center+Vector2(radius.x*.7,radius.y*.7),
  center+Vector2(0,radius.y), center+Vector2(-radius.x*.7,radius.y*.7)
 ]),color)
