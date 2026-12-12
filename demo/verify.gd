extends SceneTree

var failed = false

func check(ok, description):
	if ok:
		print("PASS  ",description)
	else:
		printerr("FAIL  ",description)
		failed = true

func key(code, pressed=true):
	var ev = InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)
	await process_frame
	await process_frame

func tap(code):
	await key(code)
	await key(code,false)

func _initialize(): call_deferred("test")

func test():
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	await process_frame
	var shop = current_scene
	print("EDITION  ", "complete" if shop.full else "starter")
	if OS.get_cmdline_user_args().has("complete"): check(shop.full,"complete content detected")
	if OS.get_cmdline_user_args().has("starter"): check(not shop.full,"starter content detected")
	check(shop.pieces.skyline.texture.get_width()==1920,"approved skyline loaded at source resolution")
	check(shop.pieces.door.texture == shop.tex("slider_closed"),"initial entry closed")
	await tap(KEY_1)
	check(shop.door_open and shop.pieces.door.texture==shop.tex("slider_open"),"door opens via key 1")
	await tap(KEY_1)
	check(not shop.door_open and shop.pieces.door.texture==shop.tex("slider_closed"),"entry closes again")
	await tap(KEY_2)
	check(not shop.sign_on and shop.pieces.sign.texture==shop.tex("lightbox_off"),"sign switches off")
	if shop.full: check(not shop.pieces.sign_glow.visible,"warm light pool switches off")
	await tap(KEY_2)
	await create_timer(.22).timeout
	check(shop.sign_on and shop.pieces.sign.texture==shop.tex("lightbox_on"),"sign relights")
	await tap(KEY_3)
	if shop.full:
		check(not shop.cooler_lit and not shop.pieces.cool_glow.visible and shop.pieces.cooler.texture==shop.tex("chiller_open"),"open chiller and ambient light state")
		await tap(KEY_3)
		check(shop.cooler_lit and shop.pieces.cool_glow.visible and shop.pieces.cooler.texture==shop.tex("chiller_lit"),"chiller shuts and relights")
	else: check(not shop.controls.has(3) and not shop.pieces.has("cooler"),"starter has no chiller interaction")
	await tap(KEY_4)
	var audible = false
	for p in get_nodes_in_group("one_shots"):
		if p.get_meta("sound_id")=="scanner_beep" and p.playing and p.stream==shop.samples.scanner_beep: audible=true
	check(shop.scans==1 and audible and shop.pieces.clerk.texture==shop.tex("clerk_checkout"),"checkout pose, counter and active scanner WAV")
	await tap(KEY_5)
	check(shop.shutter_open and shop.pieces.shutter.texture==shop.tex("shutter_open"),"loading shutter opens")
	await tap(KEY_5)
	check(not shop.shutter_open,"loading shutter closes")
	await key(KEY_D)
	await create_timer(.15).timeout
	await key(KEY_D,false)
	check(shop.pan>0 and absf(shop.layers.world.position.x)>absf(shop.layers.sky.position.x) and shop.layers.rain.position.y!=0,"independent sky, world and rain motion")
	await key(KEY_LEFT)
	await create_timer(1.5).timeout
	await key(KEY_LEFT,false)
	check(absf(shop.clerk_x-367.1)<0.5,"closed entrance blocks the walking clerk")
	await tap(KEY_1)
	await key(KEY_LEFT)
	await create_timer(0.35).timeout
	await key(KEY_LEFT,false)
	check(shop.clerk_x < 340,"open entrance permits passage")
	await tap(KEY_M)
	check(shop.ambience.stream_paused,"rain muted")
	await tap(KEY_M)
	check(not shop.ambience.stream_paused and shop.ambience.playing,"rain resumes")
	var families = {}
	for row in shop.read_json("res://catalog.json"):
		if not families.has(row.family):
			families[row.family] = load("res://pieces/"+row.family+".tscn").instantiate()
		var piece = families[row.family]
		if not piece.set_state(row.id) or piece.texture!=shop.tex(row.id): failed=true
	for piece in families.values():
		var before = piece.texture
		if piece.set_state("absent") or piece.texture!=before: failed=true
		piece.free()
	check(not failed,"reusable pieces instantiate; all states and unknown-ID handling checked")
	await shop.stop_audio()
	print("RESULT  ", "FAIL" if failed else "PASS")
	quit(1 if failed else 0)
