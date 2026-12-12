extends Node2D

var paths = {}
var pieces = {}
var layers = {}
var controls = {}
var textures = {}
var samples = {}
var full = false
var door_open = false
var sign_on = true
var cooler_lit = true
var shutter_open = false
var scans = 0
var elapsed = 0.0
var pan = 0.0
var action_timer = 0.0
var step_timer = 0.0
var customer_x = 787.0
var heading = 1.0
var light_timer = 0.0
var clerk_x = 563.0
var closing = false
var status: Label
var hud: CanvasLayer
var ambience: AudioStreamPlayer

func read_json(path):
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func _ready():
	get_tree().auto_accept_quit = false
	for row in read_json("res://catalog.json"):
		paths[row.id] = "res://assets/png/1x/%s/%s.png" % [row.category, row.id]
	full = paths.has("chiller_lit")
	for band in ["sky", "mid", "world", "rain"]:
		layers[band] = Node2D.new()
		add_child(layers[band])
	for row in read_json("res://demo/layout.json"):
		draw_piece(row)
	for sound in read_json("res://audio/index.json"):
		samples[sound.id] = load("res://audio/" + sound.id + ".wav")
	ambience = AudioStreamPlayer.new()
	add_child(ambience)
	var rain = samples.rain_asphalt_loop.duplicate()
	rain.loop_mode = AudioStreamWAV.LOOP_FORWARD
	rain.loop_end = int(round(rain.get_length() * rain.mix_rate))
	ambience.stream = rain
	ambience.volume_db = -17
	ambience.play()
	build_hud()

func tex(id):
	if not textures.has(id):
		textures[id] = load(paths[id])
	return textures[id]

func draw_piece(row):
	var parent = layers[row.layer]
	if row.type == "text":
		var tag = make_label(row.text,row.xy[0],row.xy[1],row.size,Color(row.color))
		parent.add_child(tag)
		return
	var b = row.box
	if row.type == "rect":
		var patch = ColorRect.new()
		patch.position = Vector2(b[0],b[1])
		patch.size = Vector2(b[2],b[3])
		patch.color = Color(row.color)
		patch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(patch)
		return
	var spr = Sprite2D.new()
	spr.centered = false
	spr.texture = load("res://assets/backgrounds/parallax_midnight_skyline.jpg") if row.type == "background" else tex(row.id)
	spr.position = Vector2(b[0],b[1])
	spr.scale = Vector2(b[2],b[3]) / spr.texture.get_size()
	spr.modulate.a = row.get("alpha",1.0)
	parent.add_child(spr)
	if row.get("key","") != "":
		pieces[row.key] = spr

func make_label(caption,x,y,point_size,color):
	var tag = Label.new()
	tag.text = caption
	tag.position = Vector2(x,y)
	tag.add_theme_font_size_override("font_size",point_size)
	tag.add_theme_color_override("font_color",color)
	return tag

func build_hud():
	hud = CanvasLayer.new()
	add_child(hud)
	var strip = ColorRect.new()
	strip.position = Vector2(0,626)
	strip.size = Vector2(1280,94)
	strip.color = Color("#202634")
	hud.add_child(strip)
	hud.add_child(make_label("NIGHT MART   /   SHIFT CONTROLS",33,635,16,Color("#f6dbaf")))
	status = make_label("Ready for the night shift",850,635,16,Color("#a1c7ba"))
	hud.add_child(status)
	var actions = [[1,"Glass door"],[2,"Lightbox"],[4,"Scan item"],[5,"Shutter"]]
	if full: actions.insert(2,[3,"Chiller"])
	for i in range(actions.size()):
		var action = actions[i]
		var btn = Button.new()
		btn.text = "%d   %s" % [action[0],action[1]]
		btn.position = Vector2(32+i*151,668)
		btn.size = Vector2(141,35)
		btn.focus_mode = Control.FOCUS_NONE
		btn.pressed.connect(activate.bind(action[0]))
		hud.add_child(btn)
		controls[action[0]] = btn
	hud.add_child(make_label("← / →   Walk     A / D   Pan     M   Rain",850,675,16,Color("#ddd1bc")))

func sound(id):
	var player = AudioStreamPlayer.new()
	player.stream = samples[id]
	player.set_meta("sound_id",id)
	player.add_to_group("one_shots")
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()

func activate(action):
	match action:
		1:
			door_open = not door_open
			pieces.door.texture = tex("slider_open" if door_open else "slider_closed")
			sound("door_slide_open" if door_open else "door_slide_close")
			if door_open: sound("welcome_chime")
			status.text = "Entrance open" if door_open else "Entrance closed"
		2:
			sign_on = not sign_on
			light_timer = 0.16 if full and sign_on else 0.0
			pieces.sign.texture = tex(("lightbox_flicker" if light_timer > 0 else "lightbox_on") if sign_on else "lightbox_off")
			if full: pieces.sign_glow.visible = sign_on
			status.text = "Lightbox lit" if sign_on else "Lightbox off"
		3:
			if not full: return
			cooler_lit = not cooler_lit
			pieces.cooler.texture = tex("chiller_lit" if cooler_lit else "chiller_open")
			pieces.cool_glow.visible = cooler_lit
			sound("freezer_seal")
			status.text = "Chiller shut and lit" if cooler_lit else "Chiller open for restock"
		4:
			scans += 1
			action_timer = 0.7
			pieces.clerk.texture = tex("clerk_checkout")
			if full: pieces.pos.texture = tex("pos_on")
			sound("scanner_beep")
			status.text = "Checkout   /   %02d items scanned" % scans
		5:
			shutter_open = not shutter_open
			pieces.shutter.texture = tex("shutter_open" if shutter_open else "shutter_closed")
			if full: sound("shutter_roll")
			status.text = "Loading bay open" if shutter_open else "Loading bay closed"
		6:
			ambience.stream_paused = not ambience.stream_paused
			status.text = "Rain muted" if ambience.stream_paused else "Rain playing"

func _unhandled_key_input(event):
	if not event is InputEventKey or not event.pressed or event.echo: return
	var bindings = {KEY_1:1,KEY_2:2,KEY_3:3,KEY_4:4,KEY_5:5,KEY_M:6}
	if event.keycode == KEY_ESCAPE:
		finish_shift()
		return
	if bindings.has(event.keycode):
		activate(bindings[event.keycode])
		get_viewport().set_input_as_handled()

func _process(delta):
	elapsed += delta
	var move = float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
	pan = clampf(pan + move * delta * 105.0,-65,65)
	layers.sky.position.x = -pan*.20
	layers.mid.position.x = -pan*.48
	layers.world.position.x = -pan
	layers.rain.position = Vector2(-pan*1.13-fmod(elapsed*9,9),fmod(elapsed*52,13))
	if light_timer > 0:
		light_timer -= delta
		if light_timer <= 0 and sign_on: pieces.sign.texture = tex("lightbox_on")
	action_timer = maxf(0,action_timer-delta)
	var walk = float(Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_LEFT))
	var next_x = clampf(clerk_x+walk*155*delta,173,611)
	for threshold in [204.0,367.0]:
		var blocked = not shutter_open if threshold == 204.0 else not door_open
		if blocked and (clerk_x-threshold)*(next_x-threshold)<=0 and walk!=0:
			next_x = threshold+0.1 if clerk_x>=threshold else threshold-0.1
	walk = signf(next_x-clerk_x)
	clerk_x = next_x
	pieces.clerk.position.x = clerk_x
	pieces.clerk.position.y = lerpf(441,389,clampf((clerk_x-424)/75,0,1))
	if walk != 0: pieces.clerk.flip_h = walk < 0
	var shift = fmod(elapsed,10)
	if action_timer <= 0:
		var pose = "clerk_wipe" if shift > 6 and shift < 7.4 else "clerk_idle"
		var phase = int(elapsed*(4.0 if pose=="clerk_wipe" else 1.2))%4
		if phase > 0: pose += str(phase+1)
		pieces.clerk.texture = tex(pose)
		if walk != 0: pieces.clerk.texture = tex("clerk_walk%d" % (int(elapsed*7)%4+1))
		if full: pieces.pos.texture = tex("pos_off")
	else:
		var phase = mini(3,int((0.7-action_timer)*5.7))
		pieces.clerk.texture = tex("clerk_checkout" if phase == 0 else "clerk_checkout%d" % (phase+1))
	if full:
		customer_x += heading*delta*25
		if customer_x >= 890 or customer_x <= 756:
			heading *= -1
			customer_x = clampf(customer_x,756,890)
		pieces.student.position.x = customer_x
		pieces.student.flip_h = heading < 0
		pieces.student.texture = tex("student_walk%d" % (1+int(elapsed*6)%4))
		pieces.commuter.texture = tex("commuter_idle2" if int(elapsed*.8)%3==1 else "commuter_idle")
		pieces.traveler.texture = tex("traveler_idle2" if int(elapsed)%4==0 else "traveler_idle")
	step_timer -= delta
	if walk != 0 and step_timer <= 0:
		sound("footsteps_sneakers")
		step_timer = 1.6

func stop_audio():
	set_process(false)
	set_process_unhandled_key_input(false)
	for player in get_children():
		if player is AudioStreamPlayer:
			player.stop()
			player.stream = null
	# Let the mixer release its pending playbacks before the scene tree exits.
	await get_tree().create_timer(0.65).timeout

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():
		finish_shift()

func finish_shift():
	if closing: return
	closing = true
	await stop_audio()
	get_tree().quit()
