class_name Notices
extends RichTextLabel

const TITLES = ["Perfect Jump", "Godot Engine", "Godot contributors", "Godot dependencies",
	"godot-sqlite", "SQLite", "godot-cpp", "Nunito"]
const FILES = ["LICENSE","godot.txt","godot-AUTHORS.md","godot-COPYRIGHT.txt",
	"godot-sqlite.md","sqlite.md","godot-cpp.md","nunito-OFL.txt"]

func _ready() -> void:
	hide()
	bbcode_enabled = false
	selection_enabled = false
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_theme_font_override("normal_font",preload("res://ui/Nunito.ttf"))
	add_theme_font_size_override("normal_font_size",17)

func display(index: int, color: Color) -> void:
	add_theme_color_override("default_color",color)
	var path := "res://" if index==0 else "res://third_party/licenses/"
	text = FileAccess.get_file_as_string(path+FILES[index])
	show()
	scroll_to_line(0)

func drag(event: InputEventScreenDrag) -> void:
	if visible and get_rect().has_point(event.position):
		get_v_scroll_bar().value -= event.relative.y/scale.y
