class_name RankingView
extends Control

# Future view model, never mounted by the offline home.
var top: Array = []
var personal := {}

func present(result: Dictionary) -> Error:
	if not OnlineServices.FLAGS.ranking:
		return ERR_UNAVAILABLE
	top = result.top.slice(0,OnlineServices.LIMIT)
	personal = result.personal
	queue_redraw()
	return OK

func _draw() -> void:
	if not OnlineServices.FLAGS.ranking:
		return
	var font := ThemeDB.fallback_font
	draw_string(font,Vector2(16,36),"Ranking",0,-1,28)
	draw_string(font,Vector2(16,78),"Top 100",0,-1,20)
	var y := 110
	for row in top:
		draw_string(font,Vector2(16,y),"%d   %s   %s"%[row.rank,row.nickname,Overlay.number(row.score)])
		y += 36
	if personal:
		draw_string(font,Vector2(16,y+20),"Your Position   #%d    High Score   %s"%[personal.rank,Overlay.number(personal.score)])
	custom_minimum_size.y = y+60
