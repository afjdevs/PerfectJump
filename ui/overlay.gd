class_name Overlay
extends Control

const FONT = preload("res://ui/Nunito.ttf")
const BLUE = Color("397bd9")
const GOLD = Color("d4af37")
const WHITE = Color.WHITE
var heavy := FontVariation.new()
var medium := FontVariation.new()
var ink: Color
var subtle: Color
var panel: Color
var bg: Color
var accent: Color
var page := ""
var prefs: Dictionary
var totals: Dictionary
var rows := []
var has_save := false
var score := 0
var record := false
var offset := 0
var actions := {}
var notices := Notices.new()
var notice_id := 0
var held := ""
var h := 768.0
var unit := 1.0
var origin := Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(notices)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var weight := TextServerManager.get_primary_interface().name_to_tag("wght")
	heavy.base_font = FONT
	medium.base_font = FONT
	heavy.variation_opentype = {weight:950}
	medium.variation_opentype = {weight:690}

func show_page(next: String) -> void:
	if page != next:
		actions.clear()
		held = ""
		modulate.a = 0.5
		create_tween().tween_property(self,"modulate:a",1.0,0.14)
	page = next
	if page=="notice":
		notices.display(notice_id,ink)
	elif notices.visible:
		notices.hide()
		notices.text = ""
	queue_redraw()

func hit(point: Vector2) -> String:
	for key in actions:
		if actions[key].has_point((point-origin)/unit):
			return key
	return ""

func text_at(value, x, y, px, color, bold := false, span := 390.0, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var font := heavy if bold else medium
	var phrase := str(value)
	var fs := int(px)
	while fs>10 and font.get_string_size(phrase,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x > span:
		fs -= 1
	var base: float = y+(font.get_ascent(fs)-font.get_descent(fs))*0.5
	draw_string(font,Vector2(x-span/2,base),phrase,align,span,fs,color)

func box(rect: Rect2, color: Color, radius := 18) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	draw_style_box(style,rect)

func button(action: String, label: String, y: float, primary := false, x := 216.0, w := 322.0, height := 55.0) -> void:
	var rect := Rect2(x-w/2,y-height/2,w,height)
	actions[action] = rect
	var down := held==action
	if primary and not down:
		box(Rect2(rect.position+Vector2(0,4),rect.size),Color("235ab1"))
	if down:
		rect.position.y += 2
	var shade := BLUE if primary else panel
	box(rect,shade.darkened(0.08) if down else shade)
	text_at(label,x,rect.get_center().y,21 if primary else 17,WHITE if primary else ink,true,w-18)

func line_icon(kind: String, x: float, y: float, color: Color, factor := 1.0) -> void:
	draw_set_transform(origin+Vector2(x,y)*unit,0,Vector2.ONE*unit*factor)
	match kind:
		"sound":
			draw_colored_polygon(PackedVector2Array([Vector2(-12,-4),Vector2(-7,-4),Vector2(0,-10),Vector2(0,10),Vector2(-7,4),Vector2(-12,4)]),color)
			if prefs.sound:
				for r in [6,11]:
					draw_arc(Vector2.ZERO,r,-0.8,0.8,18,color,2.5,true)
			else:
				for d in [-1,1]:
					draw_line(Vector2(4,d*4),Vector2(12,-d*4),color,2.5,true)
		"theme":
			if prefs.dark:
				draw_circle(Vector2.ZERO,5,color)
				for i in 8:
					var u := Vector2.from_angle(i*PI/4)
					draw_line(u*8,u*12,color,2.2,true)
			else:
				draw_circle(Vector2.ZERO,10,color,true,-1,true)
				draw_circle(Vector2(4,-4),8.5,panel,true,-1,true)
		"statistics":
			for i in 3:
				var length: int = [13,24,18][i]
				box(Rect2(-13+i*10,12-length,6,length),color,3)
		"ranking":
			draw_arc(Vector2(0,-7),9,0,PI,32,color,3,true)
			draw_line(Vector2(-10,-8),Vector2(10,-8),color,3,true)
			for side in [-1,1]:
				draw_arc(Vector2(9*side,-6),5,-PI/2 if side==1 else 0,PI/2 if side==1 else 1.5*PI,18,color,2.4,true)
			draw_line(Vector2(0,1),Vector2(0,9),color,3,true)
			draw_line(Vector2(-7,10),Vector2(7,10),color,3,true)
		"color":
			for i in 3:
				draw_circle(Vector2.from_angle(i*TAU/3-PI/2)*7,7,[Color("ee8736"),Color("41a66c"),BLUE][i],true,-1,true)
		"play":
			draw_colored_polygon(PackedVector2Array([Vector2(-6,-9),Vector2(9,0),Vector2(-6,9)]),color)
	draw_set_transform(origin,0,Vector2.ONE*unit)

func toggles() -> void:
	for kind in ["sound","theme"]:
		var x := 326 if kind=="sound" else 382
		actions[kind] = Rect2(x-25,13,50,50)
		draw_circle(Vector2(x,38),23,panel if held!=kind else accent.lightened(0.4),true,-1,true)
		line_icon(kind,x,38,ink)

func logo(y: float) -> void:
	var first := heavy.get_string_size("Perfect",HORIZONTAL_ALIGNMENT_LEFT,-1,50).x
	var second := heavy.get_string_size("Jump",HORIZONTAL_ALIGNMENT_LEFT,-1,50).x
	var start := (432-first-second-12)*0.5
	text_at("Perfect",start+first/2,y,50,ink,true,first+3)
	text_at("Jump",start+first+12+second/2,y,50,accent,true,second+3)
	for i in 5:
		draw_circle(Vector2(start+first+23+i*14,y-32-i*(5-i)*1.85),2.1+i*0.36,accent,true,-1,true)

func home_page() -> void:
	toggles()
	logo(h*0.148)
	text_at("HIGH SCORE",216,h*0.232,14,subtle,true)
	text_at(number(totals.best),216,h*0.283,38,ink,true)
	var y := h*(0.682 if has_save else 0.724)
	button("play","Continue" if has_save else "Play",y,true)
	line_icon("play",151 if has_save else 168,y,WHITE,0.85)
	if has_save:
		actions["new"] = Rect2(126,y+31,180,46)
		text_at("New Game",216,y+54,17,accent,true)
	for i in 3:
		var x := 95+i*121
		var key: String = ["ranking","statistics","color"][i]
		var center := h*0.837
		if i>0:
			actions[key] = Rect2(x-54,center-28,108,80)
		draw_circle(Vector2(x,center),24,panel if key!=held else accent.lightened(0.4),true,-1,true)
		line_icon(key,x,center,subtle if i==0 else accent,1.1)
		text_at(key.capitalize(),x,center+40,15,subtle if i==0 else ink,true)
		if i==0:
			text_at("Coming Soon",x,center+58,12,subtle)
	actions.privacy = Rect2(78,h-49,90,44)
	actions.credits = Rect2(175,h-49,110,44)
	text_at("Privacy",134,h-27,14,subtle,true)
	text_at("•    AFJ Devs    •    v1.0.0",258,h-27,14,subtle)

static func number(value: int) -> String:
	var s := str(value)
	for i in range(s.length()-3,0,-3):
		s = s.insert(i,",")
	return s

func stats_page() -> void:
	var full := page=="history"
	text_at("All Games" if full else "Statistics",216,0.07*h,32,ink,true)
	if not full:
		box(Rect2(31,h*0.126,370,h*0.211),panel,23)
		text_at("HIGH SCORE",216,h*0.156,13,subtle,true)
		text_at(number(totals.best),216,h*0.201,34,ink,true)
		var seconds := int(totals.seconds)
		var time := "%dh %02dm %02ds"%[seconds/3600,seconds/60%60,seconds%60]
		for i in 3:
			var x := 95+i*121
			text_at(["Games Played","Total Jumps","Time Played"][i],x,h*0.263,13,subtle)
			text_at([number(totals.games),number(totals.jumps),time][i],x,h*0.298,17,ink,true,113)
		text_at("RECENT GAMES",216,h*0.38,15,subtle,true)
	var start := 0.154 if full else 0.427
	var step := 0.067 if full else 0.039
	if rows.is_empty():
		text_at("No completed games yet.",216,0.56*h,18,subtle)
	for i in rows.size():
		var row: Dictionary = rows[i]
		var y: float = (start+i*step)*h
		var dt := Time.get_datetime_dict_from_unix_time(int(row.ended/1000000)+Time.get_time_zone_from_system().bias*60)
		var month: String = "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split(" ")[dt.month-1]
		text_at("%s %d, %d"%[month,dt.day,dt.year],140,y,16,ink,false,183,HORIZONTAL_ALIGNMENT_LEFT)
		text_at(number(row.jumps),310,y,17,ink,true,144,HORIZONTAL_ALIGNMENT_RIGHT)
		if row.record:
			line_icon("ranking",226,y,GOLD,0.73)
		if i+1<rows.size():
			draw_line(Vector2(48,y+h*step/2),Vector2(384,y+h*step/2),Color(subtle,0.15))
	if full:
		if offset>0:
			button("previous","Previous",0.846*h,false,128,155,45)
		if offset+rows.size()<totals.games:
			button("next","Next",0.846*h,false,304,155,45)
	elif totals.games>10:
		button("history","View All Games",0.846*h,true,216,322,44)
	button("home","Back",0.932*h,false,216,322,46)

func _draw() -> void:
	if page=="":
		return
	actions.clear()
	var safe := Rect2(Vector2.ZERO,size)
	if OS.has_feature("android"):
		var pixels := DisplayServer.get_display_safe_area()
		var inverse := get_viewport().get_screen_transform().affine_inverse()
		safe = safe.intersection(inverse*Rect2(pixels))
	unit = minf(safe.size.x/432.0,safe.size.y/768.0)
	h = safe.size.y/unit
	origin = safe.position+Vector2((safe.size.x-432*unit)/2,0)
	ink = Color("f4f4f6" if prefs.dark else "30343b")
	subtle = Color("b9c5d7" if prefs.dark else "606c80")
	panel = Color("323a47" if prefs.dark else "ffffff")
	bg = Color("20242b" if prefs.dark else "f4f4f2")
	accent = Color("80b6ff") if prefs.dark else BLUE
	draw_set_transform(origin,0,Vector2.ONE*unit)
	match page:
		"home": home_page()
		"game":
			toggles()
			text_at(number(score),146,40,37,ink,true,232,HORIZONTAL_ALIGNMENT_LEFT)
			button("exit","Save / Exit",h-46,false,92,128,47)
			if not totals.taught:
				box(Rect2(35,h*0.755,362,51),panel,25)
				text_at("Hold to charge. Release to jump.",216,h*0.755+25,18,ink,true)
		"color":
			text_at("Character Color",216,h*0.137,34,ink,true)
			for i in 8:
				var center := Vector2(87+i%4*86,h*0.71+i/4*71)
				actions["paint"+str(i)] = Rect2(center-Vector2.ONE*32,Vector2.ONE*64)
				draw_circle(center,26,Color(Balance.PALETTE[i]),true,-1,true)
				draw_circle(center,26,Color(subtle,0.42),false,1.5,true)
				if i==prefs.color:
					draw_circle(center,31,accent,false,3,true)
			button("home","Back",0.926*h)
		"statistics","history": stats_page()
		"over":
			text_at("Game Over",216,0.213*h,44,ink,true)
			if record:
				text_at("NEW HIGH SCORE!",216,0.304*h,21,GOLD,true)
			text_at(number(score),216,0.424*h,66,ink,true)
			text_at("Jumps",216,0.502*h,20,subtle,true)
			text_at("High Score   "+number(totals.best),216,0.584*h,22,ink,true)
			button("again","Play Again",0.744*h,true)
			button("home","Main Menu",0.848*h)
		"confirm":
			text_at("Start a new game?",216,0.32*h,32,ink,true)
			text_at("Your saved game will be discarded.",216,0.4*h,19,subtle)
			button("again","Discard & Start",0.607*h,true)
			button("home","Cancel",0.71*h)
		"credits":
			text_at("Credits",216,h*0.104,32,ink,true)
			logo(h*0.35)
			text_at("Developed by AFJ Devs",216,h*0.448,22,ink,true)
			text_at("© 2026 AFJ Devs. All rights reserved.",216,h*0.503,17,subtle)
			button("licenses","Third-Party Licenses",h*0.747,true)
			button("home","Back",h*0.855)
		"licenses":
			text_at("Third-Party Licenses",216,h*0.093,30,ink,true)
			for i in range(1,Notices.TITLES.size()):
				button("license"+str(i),Notices.TITLES[i],h*(0.108+i*0.096),false,216,340,54)
			button("credits","Back",h*0.905,true)
		"notice":
			text_at(Notices.TITLES[notice_id],216,h*0.07,26,ink,true)
			notices.position = origin+Vector2(26,h*0.127)*unit
			notices.scale = Vector2.ONE*unit
			notices.size = Vector2(380,h*0.717)
			button(notice_parent(),"Back",h*0.92)
		"privacy":
			text_at("Privacy",216,h*0.18,34,ink,true)
			var lines := ["Perfect Jump works offline.","Your saved game, preferences and","history stay on this device.","","No accounts, ads or analytics.","Clearing app data erases your progress.","","AFJ Devs   •   Version 1.0.0"]
			for i in lines.size():
				text_at(lines[i],216,h*0.323+i*32,18,ink)
			button("license0","Perfect Jump License",h*0.695)
			button("credits","Credits & Licenses",h*0.788)
			button("home","Back",h*0.881)
		"error":
			text_at("Storage unavailable",216,h*0.4,29,ink,true)
			text_at("Check free space and restart the game.",216,h*0.5,17,subtle)


func notice_parent() -> String:
	return "privacy" if notice_id == 0 else "licenses"
