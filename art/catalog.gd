class_name Catalog
extends Sculpt

const NAMES = [
	"Chamfer","Spool","Capsule","Pillow","Orbit","Terraces","Bridge","Lens","Keystone","Inlay",
	"Mailbox","Parcel","Tin","Suitcase","Stove pot","Radio","Present","Clock","Camera","Washer",
	"Cookie","Chocolate","Layer cake","Waffle","Macaron","Sandwich","Kiwi","Toast","Sushi","Ice cream bar",
	"Book","Eraser","Calculator","Cassette","Notepad","Tape roll","Clipboard","Calendar","Keyboard","Ink pot",
	"Die","Domino","Wood block","Checkerboard","Vinyl","Gamepad","Drum","Playing card","Target","Toy truck",
	"Rotunda","Portico","Basalt","Lantern","Funnel","Ziggurat","Cascade","Cut gem","Hourglass","Cantilever",
	"Toaster","Television","Hob","Nightstand","Speaker","Cooler","Microwave","Basket","Aquarium","Scale",
	"Pizza","Burger","Cherry pie","Swiss cheese","Jam bun","Nigiri","Watermelon","Licorice","Cinnamon roll","Flan",
	"Watercolors","Floppy disk","Air mail","Filing cabinet","Phone","Safe","Stamp","Pinboard","Printer","Workstation",
	"Twist puzzle","Xylophone","Football pitch","Stud brick","School bus","Billiards","Compass","Handheld","Treasure","Pinball"]
const MILK = "fff3d8"
const INK = "27334c"
const RED = "ea5e53"
const JADE = "44b598"
const SUN = "ffc25b"
const TEAL = "258598"
const WOOD = "d48a50"
const COCOA = "683d38"
const LILAC = "9985e8"
const SKY = "68bfe2"
const SILVER = "cad8e2"
var s: Vector3
static var meshes := {}

static func mesh(id: int) -> ArrayMesh:
	if not meshes.has(id):
		var artist := Catalog.new()
		artist.s = Footprint.spec(id)
		artist.design(id)
		meshes[id] = artist.finish()
	return meshes[id]

# All measurements in units of platform radius, top at y = 0.
func layer(color, top := 0.0, h := 0.91, scale := 1.0) -> void:
	slab(color,s.x*scale,s.y*scale,h,top-h/2,s.z*scale)

func mark(color,x,z,w,d,r := 0.02,angle := 0.0,lift := 0.0) -> void:
	slab(color,w,d,0.014,0.003+lift,r,x,z,Vector3(0,angle,0))

func dot(color,x,z,r,lift := 0.0) -> void:
	mark(color,x,z,r,r,r,0,lift)

func face(color,x,y,w,h,r := 0.03,extra := 0.0) -> void:
	slab(color,w,h,0.04,y,r,x,s.y+extra,Vector3(PI/2,0,0))

func wheel(x,y,r) -> void:
	face(INK,x,y,r,r,r,0.01)
	face(SILVER,x,y,r*0.5,r*0.5,r,0.04)

func grid(cols,rows,dx,dz,w,d,color,z := 0.0,lift := 0.0) -> void:
	for i in cols:
		for j in rows:
			mark(color,(i-(cols-1)*0.5)*dx,z+(j-(rows-1)*0.5)*dz,w,d,0.036,0,lift)

func design(id: int) -> void:
	if id >= 50:
		match id / 10:
			5: architecture(id)
			6: household(id)
			7: bakery(id)
			8: stationery(id)
			9: playroom(id)
		return
	match id:
		0:
			layer("63cbaa",0,0.82)
			layer("327972",-0.82,0.11,0.92)
			layer("9be1c3",-0.93,0.12,0.97)
		1:
			layer(SKY,0,0.2)
			layer(TEAL,-0.2,0.62,0.76)
			layer(SKY,-0.82,0.2)
			dot(MILK,0,0,0.36)
			dot(TEAL,0,0,0.24,0.01)
		2:
			layer("f38769",0,0.38)
			layer(MILK,-0.38,0.14)
			layer(RED,-0.52,0.35)
			mark(MILK,0,0,0.27,0.06,0.06)
		3:
			layer(LILAC,0,0.71)
			layer("7062ae",-0.71,0.28,0.82)
			for side in [-1,1]:
				mark("dcd1ff",side*0.65,0,0.045,0.35,0.045)
		4:
			layer(SUN,0,0.28)
			for i in 5:
				layer(["db793c","ffae40"][i%2],-0.28-i*0.13,0.13,0.72+0.15*sin(i*PI/4))
			dot("ffe8a9",0,0,0.68)
			dot(SUN,0,0,0.56,0.01)
		5:
			for i in 4:
				layer(["9ddded","5bb3d4","3689b3","2b617f"][i],-i*0.24,0.24,1-i*0.09)
		6:
			layer("e28aa8",0,0.38)
			for x in [-0.66,0.66]:
				slab("bb628a",0.27,0.68,0.66,-0.71,0.18,x)
		7:
			layer(TEAL,0,0.16)
			for i in 7:
				layer("73d7cd",-0.16-i*0.11,0.11,sqrt(1-pow((i+1)*0.12,2)))
			dot("a0ece0",0,0,0.46)
		8:
			layer("ffb570",0,0.45)
			layer(COCOA,-0.45,0.4,0.62)
			layer("ee8550",-0.85,0.24,1.1)
			mark(MILK,0,0,0.27,0.27,0.05,PI/4)
		9:
			layer("50638d")
			mark("93abbc",0,0,0.78,0.78,0.24)
			mark(INK,0,0,0.66,0.66,0.2,0,0.01)
			dot(JADE,0,0,0.28,0.02)
		10:
			layer(RED,0,1.22)
			face(INK,0,-0.32,0.73,0.088)
			face("ffae87",0,-0.21,0.78,0.04)
			face(MILK,0,-0.8,0.38,0.22)
			for x in [-1,1]:
				slab(RED,0.2,0.012,0.02,-0.76,0.01,x*0.17,0.71,Vector3(0,0,x*0.52))
			slab(INK,0.02,0.036,0.74,-0.55,0.01,1,0)
			slab(SUN,0.03,0.18,0.21,-0.25,0.02,1,0.15)
		11:
			layer("d59e66")
			mark("f6d699",0,0,0.16,0.99)
			face("f6d699",0,-0.22,0.16,0.22)
			face(MILK,-0.49,-0.54,0.32,0.21)
			for i in 6:
				face(INK,-0.69+i*0.068,-0.56,0.016,0.1,0.005,0.023)
		12:
			layer(SILVER,0,0.12)
			layer(RED,-0.12,0.95,0.96)
			layer(SILVER,-1.07,0.1)
			dot("97aabe",0,0,0.84)
			mark(MILK,0,0,0.17,0.32,0.16,0,0.012)
			face(MILK,0,-0.6,0.32,0.32,0.32,-0.03)
		13:
			layer("ac684b")
			for x in [-0.61,0.61]:
				mark(COCOA,x,0,0.076,0.68)
				face(COCOA,x,-0.45,0.076,0.44)
				face(SUN,x,-0.43,0.11,0.1,0.02,0.03)
			face(INK,0,-0.48,0.26,0.06)
		14:
			layer("dae6e9",0,0.16)
			layer(TEAL,-0.16,0.91,0.96)
			dot(INK,0,0,0.23)
			for x in [-1,1]:
				slab(INK,0.17,0.26,0.14,-0.32,0.09,x*1.03)
		15:
			layer("f1aa70",0,1.12)
			face(COCOA,-0.38,-0.56,0.42,0.42,0.42)
			for i in 5:
				face(WOOD,-0.38,-0.76+i*0.1,0.28,0.014,0.01,0.025)
			face(MILK,0.47,-0.39,0.32,0.12)
			for x in [0.32,0.67]:
				wheel(x,-0.79,0.115)
		16:
			layer(LILAC,0,0.28)
			layer("8056b3",-0.28,0.74,0.95)
			mark(SUN,0,0,0.13,1)
			mark(SUN,0,0,1,0.13)
			face(SUN,0,-0.51,0.13,0.49,0.02,-0.035)
			for x in [-1,1]:
				mark("ffe9a6",0.2*x,0,0.24,0.15,0.13,x*0.4,0.014)
		17:
			layer(RED,0,0.59)
			dot(MILK,0,0,0.87)
			for i in 12:
				var p := Vector2.from_angle(i*PI/6)*0.71
				dot(INK,p.x,p.y,0.038,0.012)
			mark(INK,0,-0.28,0.041,0.31,0.04,0,0.02)
			mark(RED,0.19,0,0.23,0.048,0.04,0,0.02)
		18:
			layer(SILVER,0,0.29)
			layer(INK,-0.29,0.84)
			wheel(0.16,-0.61,0.46)
			face("304568",0.16,-0.61,0.19,0.19,0.19,0.07)
			face(MILK,0.23,-0.54,0.05,0.05,0.05,0.1)
			dot(RED,-0.63,0,0.17)
			face(MILK,-0.64,-0.2,0.2,0.09)
		19:
			layer("d4e1ec",0,1.54)
			wheel(0,-0.89,0.53)
			face(SKY,0,-0.89,0.37,0.37,0.37,0.065)
			face(INK,-0.4,-0.21,0.33,0.09)
			wheel(0.64,-0.2,0.11)
		_:
			if id < 30:
				food(id)
			elif id < 40:
				office(id)
			else:
				toy(id)

func food(id: int) -> void:
	match id:
		20:
			layer("e9ac65",0,0.29)
			layer(COCOA,-0.29,0.18,0.93)
			layer(WOOD,-0.47,0.29)
			for i in 11:
				var p := Vector2.from_angle(i*2.4)*sqrt(i*0.069)
				dot(COCOA,p.x,p.y,0.074+i%3*0.017)
		21:
			layer("623832",0,0.48)
			grid(4,3,0.48,0.42,0.21,0.18,"975338")
			grid(4,3,0.48,0.42,0.14,0.12,"af6b49",0,0.01)
		22:
			for i in 6:
				layer(["fff8e2","e69960","f57683"][i%3],-0.18*i,0.18)
			for i in 8:
				var p := Vector2.from_angle(i*PI/4)*0.77
				dot(RED,p.x,p.y,0.1)
		23:
			layer("ffc469",0,0.55)
			grid(5,5,0.36,0.36,0.136,0.136,"d7843f")
		24:
			layer("f8a4b5",0,0.35)
			layer("d56e87",-0.35,0.09)
			layer(MILK,-0.44,0.18,0.96)
			layer("d56e87",-0.62,0.09)
			layer("f88da6",-0.71,0.35)
		25:
			for i in 5:
				var heights := [0.0,-0.23,-0.35,-0.49,-0.64]
				layer(["f1bd78","91bf55","ee6350","ffcd48","d98943"][i],heights[i],[0.23,0.12,0.14,0.15,0.26][i],1.03 if i==1 else 1.0)
			mark(MILK,0,0,0.92,0.59,0.07)
		26:
			layer("99714c",0,0.7)
			dot("aaca50",0,0,0.94)
			dot("ffecaf",0,0,0.29,0.01)
			for i in 16:
				var p := Vector2.from_angle(i*PI/8)*0.48
				mark(INK,p.x,p.y,0.064,0.031,0.03,-i*PI/8,0.012)
		27:
			layer("aa5f36",0,0.59)
			mark("edab58",0,0,0.9,0.9,0.16)
			mark("ffec87",0,0,0.32,0.32,0.09,0.35,0.01)
		28:
			layer("23453f",0,1.04)
			dot(MILK,0,0,0.89)
			mark("fa8567",-0.16,0,0.24,0.43,0.08,0,0.012)
			mark("a2ce67",0.23,0,0.13,0.39,0.07,0,0.012)
		29:
			layer("ec828c",0,0.61)
			slab("e5b178",0.32,0.12,0.12,-0.34,0.1,1.14)
			for z in [-0.27,0.27]:
				mark("cf526d",0,z,0.7,0.055,0.055)

func office(id: int) -> void:
	match id:
		30:
			layer(RED,0,0.1)
			layer(MILK,-0.1,0.54,0.96)
			layer(RED,-0.64,0.1)
			slab("c64448",0.09,1,0.7,-0.37,0.07,-0.68)
			mark(MILK,0.08,-0.4,0.42,0.07)
			mark(SUN,0.08,-0.18,0.25,0.036)
			for y in [-0.24,-0.37,-0.5]:
				face("c6ada1",0,y,0.62,0.009,0.005,-0.054)
			face(TEAL,0.39,-0.53,0.08,0.21)
		31:
			layer("fa9493",0,0.67)
			slab(TEAL,0.44,0.685,0.685,-0.33,0.06,-0.55)
			mark(MILK,-0.54,0,0.21,0.048,0.045,0,0.01)
		32:
			layer(INK,0,0.53)
			mark("92c2a4",0,-0.64,0.62,0.21)
			grid(4,4,0.32,0.31,0.128,0.12,SILVER,0.26)
			mark(RED,0.48,0.725,0.13,0.12,0.04,0,0.012)
		33:
			layer(INK,0,0.51)
			mark(MILK,0,-0.1,0.88,0.43)
			mark(RED,0,0.18,0.88,0.09,0.02,0,0.011)
			for x in [-0.45,0.45]:
				dot(INK,x,-0.14,0.22,0.016)
				dot(SILVER,x,-0.14,0.09,0.028)
		34:
			layer("fff4a1",0,0.75)
			for i in 7:
				layer("efbe60",-0.08-i*0.1,0.012,1.005)
			for i in 6:
				mark("dab868",0,-0.48+i*0.22,0.56,0.012)
			for i in 6:
				dot(INK,-0.5+i*0.2,-0.82,0.053)
		35:
			layer(SKY,0,0.55)
			dot(MILK,0,0,0.58)
			dot("55758e",0,0,0.47,0.01)
			mark(RED,0.75,0,0.17,0.11)
		36:
			layer(WOOD,0,0.44)
			mark(MILK,0,0,0.63,0.89)
			mark(SILVER,0,-0.77,0.37,0.17,0.06,0,0.013)
			for i in 4:
				mark(TEAL,0.12,-0.34+0.3*i,0.33,0.027,0.02,0,0.016)
				dot(RED,-0.41,-0.34+0.3*i,0.058,0.016)
		37:
			layer(MILK,0,0.82)
			mark(RED,0,-0.67,0.74,0.3,0.07)
			grid(7,5,0.19,0.24,0.06,0.07,INK,0.25)
			dot(RED,0,0.25,0.1,0.014)
		38:
			layer("596880",0,0.43)
			grid(8,4,0.224,0.23,0.094,0.09,"e0e8ec",-0.134)
			mark(SUN,0,0.46,0.49,0.081)
		39:
			layer("516a9c",0,0.31)
			layer(INK,-0.31,0.76,0.91)
			dot(SKY,0,0,0.81)
			face(MILK,0,-0.69,0.34,0.21,0.06,-0.09)
			face(TEAL,0,-0.69,0.12,0.12,0.12,-0.056)

func toy(id: int) -> void:
	match id:
		40:
			layer("fff7df",0,1.88)
			for i in [-1,0,1]:
				dot(RED,i*0.54,i*0.54,0.151)
			for i in [-1,1]:
				for j in [-1,1]:
					face(INK,i*0.5,-0.94+j*0.47,0.14,0.14,0.14)
			slab(RED,0.25,0.25,0.027,-0.94,0.25,1,0,Vector3(0,0,PI/2))
		41:
			layer(INK,0,0.57)
			mark(SILVER,0,0,0.027,0.62)
			dot(RED,-0.5,0,0.146)
			for i in [-1,1]:
				for j in [-1,1]:
					dot(MILK,0.5+i*0.207,j*0.296,0.115)
		42:
			layer("ecbb79",0,1.66)
			mark(TEAL,0,0,0.86,0.86,0.09)
			mark("efcb92",0,0,0.73,0.73,0.06,0,0.011)
			for x in [-1,1]:
				mark(RED,0.2*x,0,0.09,0.54,0.04,x*0.37,0.022)
			mark(RED,0,0.16,0.21,0.07,0.03,0,0.025)
			face(RED,0,-0.83,0.69,0.69)
			face(MILK,0,-0.83,0.42,0.42,0.42,0.024)
		43:
			layer(COCOA,0,0.44)
			for i in 6:
				for j in 6:
					mark([MILK,WOOD][(i+j)%2],(i-2.5)*0.3,(j-2.5)*0.3,0.15,0.15,0.001)
		44:
			layer(INK,0,0.34)
			for i in 5:
				dot(["48526a","222637"][i%2],0,0,0.93-0.08*i,i*0.009)
			dot(RED,0,0,0.38,0.05)
			dot(MILK,0,0,0.08,0.06)
		45:
			layer("e2dfef",0,0.47)
			mark(INK,-0.47,0,0.31,0.095)
			mark(INK,-0.47,0,0.095,0.31)
			dot(RED,0.64,-0.11,0.15)
			dot(LILAC,0.32,0.14,0.15)
		46:
			layer(SUN,0,0.14)
			layer(RED,-0.14,0.84,0.94)
			layer(SUN,-0.98,0.14)
			dot(MILK,0,0,0.88)
			for i in 12:
				var p := Vector2.from_angle(i*PI/6)*0.94
				slab(MILK,0.035,0.035,0.87,-0.56,0.03,p.x,p.y)
		47:
			layer(MILK,0,0.56)
			for i in [-1,0,1]:
				mark(RED,i*0.49,i*0.71,0.28-abs(i)*0.18,0.28-abs(i)*0.18,0.025,PI/4)
			for i in 4:
				face("ccbcad",0,-0.1-i*0.12,0.66,0.012)
		48:
			layer(TEAL,0,0.64)
			for i in 5:
				dot([MILK,RED][i%2],0,0,0.96-0.175*i,i*0.009)
			dot(INK,0,0,0.11,0.05)
		49:
			layer(SUN,0,0.76)
			layer(TEAL,-0.76,0.29)
			face(SKY,0.53,-0.36,0.33,0.26)
			for x in [-0.61,0.61]:
				wheel(x,-1.04,0.29)
			for x in [-0.73,-0.43,-0.13]:
				face("e28930",x,-0.36,0.05,0.21)
			slab(SKY,0.26,0.5,0.03,-0.37,0.05,1,0,Vector3(0,0,PI/2))

# The first ring is always the usable top. Other rings describe the body below.
func profile(id: int, sections: Array) -> void:
	var ring: Array = Footprint.POLYGONS.get(id,[])
	var smooth := ring.is_empty()
	if smooth:
		for i in 40:
			ring.append(Vector2.from_angle(i*TAU/40))
	var y := 0.0
	for section in sections:
		taper(section[0],ring,y,section[1],section[2],section[3],smooth)
		y -= section[1]

func architecture(id: int) -> void:
	match id:
		50:
			profile(id,[["e8c38a",0.15,1,1],["bd7f3a",0.055,0.95,0.95],
				["d4a578",0.19,0.85,0.39],["e4c190",0.75,0.39,0.33],
				["cea176",0.28,0.33,0.78],["e5b979",0.13,0.81,0.83]])
		51:
			layer("91bfd9",0,0.17)
			layer(TEAL,-0.17,0.08,0.94)
			for x in [-0.66,0.66]:
				for z in [-0.66,0.66]:
					slab(SKY,0.16,0.16,1.03,-0.75,0.035,x,z)
					slab(MILK,0.2,0.2,0.1,-1.2,0.04,x,z)
			layer("accfe5",-1.25,0.17)
		52:
			profile(id,[["64d7ba",0.18,1,1],["2d6175",0.21,1,0.65],
				["305074",0.88,0.65,0.81],[JADE,0.09,0.81,0.85],[INK,0.21,0.85,0.94]])
		53:
			profile(id,[["ed7651",0.14,1,1],["a44543",0.13,1,0.75],
				[SUN,0.79,0.69,0.69],["a44543",0.14,0.75,0.89],["ed7651",0.11,0.89,0.89]])
			for p in Footprint.POLYGONS[id]:
				slab(COCOA,0.055,0.055,0.81,-0.67,0.055,p.x*0.69,p.y*0.69)
		54:
			profile(id,[["afa3f9",0.94,1,0.45],[MILK,0.09,0.45,0.4],
				["7356b4",0.2,0.4,0.31]])
		55:
			profile(id,[[SUN,0.66,1,0.67],["fd9251",0.42,0.67,0.46],
				[RED,0.23,0.46,0.35]])
		56:
			for i in 5:
				layer(["f58da3","ffe7cd","de5774","ffbdab","c94471"][i],-0.25*i,0.25,[1,0.58,0.7,0.83,0.96][i])
		57:
			profile(id,[["71cee6",0.17,1,1],["f8dc91",0.06,1,1],
				["3288b5",0.38,1,0.88],["245683",0.51,0.88,0.35]])
		58:
			profile(id,[["74dfce",0.09,1,1],["4cc5be",0.16,1,0.7],
				["4cc5be",0.23,0.7,0.49],["4cc5be",0.22,0.49,0.41],
				[SUN,0.12,0.41,0.41],["208d94",0.22,0.41,0.49],
				["208d94",0.23,0.49,0.7],["208d94",0.16,0.7,1]])
		59:
			layer("f8cf91",0,0.19)
			slab(RED,0.28,0.54,1.08,-0.73,0.06,-0.49)
			slab(INK,0.57,0.16,1.08,-0.73,0.04,0.22,-0.37)
			slab(MILK,0.8,0.51,0.15,-0.77,0.06,0.19,0.15)
			slab("cf7857",0.81,0.66,0.18,-1.29,0.08,0.08)

# Flat inset on the right panel (positive X).
func panel(color,z,y,w,h,r := 0.03,extra := 0.0) -> void:
	slab(color,h,w,0.04,y,r,s.x+extra,z,Vector3(0,0,PI/2))

func household(id: int) -> void:
	match id:
		60:
			layer("ffc26b",0,0.96)
			layer(INK,-0.96,0.11,0.94)
			for z in [-0.26,0.26]:
				mark(SILVER,0,z,0.83,0.18,0.11)
				mark(INK,0,z,0.75,0.095,0.08,0,0.01)
			panel(COCOA,0,-0.43,0.04,0.29)
			panel(RED,0,-0.28,0.18,0.065,0.04,0.04)
			face(MILK,0.65,-0.63,0.15,0.15,0.15)
		61:
			layer(WOOD,0,1.39)
			face(INK,-0.16,-0.69,0.74,0.58,0.14)
			face("94bac4",-0.16,-0.69,0.65,0.49,0.22,0.03)
			for y in [-0.34,-0.73]:
				face(COCOA,0.76,y,0.14,0.14,0.14)
				face(SILVER,0.76,y,0.085,0.085,0.085,0.04)
			for i in 6:
				panel(COCOA,i*0.15-0.38,-0.53,0.029,0.33)
			grid(9,1,0.16,0,0.035,0.14,COCOA,-0.32)
		62:
			layer(SILVER,0,0.53)
			layer(INK,-0.53,0.56,0.94)
			for x in [-0.47,0.47]:
				for z in [-0.47,0.47]:
					dot(INK,x,z,0.39)
					dot(RED,x,z,0.28,0.01)
					dot(INK,x,z,0.24,0.02)
			for i in 4:
				face(INK,i*0.45-0.675,-0.27,0.14,0.14,0.14)
		63:
			layer("925138",-0.15,0.9)
			layer("edb479",0,0.15,1.0)
			for y in [-0.39,-0.82]:
				face(WOOD,0,y,0.91,0.19,0.045)
				face(SUN,0,y,0.1,0.09,0.09,0.045)
			for x in [-0.77,0.77]:
				for z in [-0.77,0.77]:
					slab(COCOA,0.095,0.095,0.32,-1.19,0.05,x,z)
		64:
			layer("3e526e",0,1.75)
			for pair in [[-0.42,0.3],[-1.2,0.49]]:
				var r: float = pair[1]
				face(INK,0,pair[0],r,r,r)
				face(SUN,0,pair[0],r*0.8,r*0.8,r,0.03)
				face(INK,0,pair[0],r*0.42,r*0.42,r,0.06)
			for x in [-0.39,0,0.39]:
				dot(SILVER,x,0.58,0.085)
		65:
			layer(MILK,0,0.23)
			layer("317cc0",-0.23,0.8,0.96)
			layer("24639c",-1.03,0.15,0.93)
			mark(SILVER,0,0,0.57,0.14,0.08)
			mark("559ad6",0,0,0.43,0.065,0.06,0,0.01)
			face(INK,0,-0.25,0.19,0.15)
			face(MILK,0,-0.26,0.14,0.11,0.02,0.04)
			panel(MILK,0,-0.44,0.36,0.065)
		66:
			layer("98aebd",0,1.02)
			face(INK,-0.21,-0.5,0.7,0.41,0.06)
			face("425c70",-0.23,-0.5,0.58,0.31,0.045,0.03)
			face(SILVER,0.41,-0.5,0.04,0.3,0.02,0.06)
			face(TEAL,0.73,-0.24,0.17,0.11)
			for i in 3:
				for j in 2:
					face(RED if i==2 else SILVER,0.64+j*0.18,-0.49-i*0.15,0.068,0.051)
			for i in 5:
				panel(SILVER,-0.3,-0.2-i*0.09,0.21,0.018)
		67:
			layer("ac6030",-0.08,1.1,0.94)
			layer("e3a757",0,0.08)
			for i in range(1,6):
				layer("e5a356" if i%2 else "f3bc73",-0.2*i,0.17,0.98)
			for i in 7:
				var x := (i-3)*0.23
				slab(WOOD,0.043,0.81,1.08,-0.6,0.03,x)
				mark(WOOD,x,0,0.043,0.66)
			for i in 5:
				slab("d68d4c",0.99,0.04,1.08,-0.6,0.03,0,(i-2)*0.21)
			face(COCOA,0,-0.27,0.32,0.095,0.095)
		68:
			layer(INK,0,0.14)
			layer("4abed1",-0.14,0.96)
			layer(INK,-1.1,0.17)
			mark(TEAL,0,0,0.86,0.53,0.06)
			for x in [-0.34,0.49]:
				var y: float = -0.61+x*0.5
				face("ff9242",x,y,0.21,0.135,0.13)
				face(SUN,x-0.23,y,0.055,0.1,0.02)
				face(INK,x+0.105,y,0.03,0.03,0.03,0.03)
				face(MILK,x+0.22,y+0.16,0.035,0.035,0.035)
			for i in 5:
				var h := 0.12+0.065*(i%3)
				panel("277a67",0.39-i*0.19,-1.1+h,0.065,h,0.06)
		69:
			layer("b6dfc9",0,0.31)
			layer(TEAL,-0.31,0.15,0.95)
			dot(MILK,0,-0.48,0.39)
			for i in 7:
				var a := (i-3)*0.47
				mark(INK,sin(a)*0.31,-0.48-cos(a)*0.31,0.014,0.041,0.01,-a,0.01)
			mark(RED,0.06,-0.52,0.031,0.19,0.02,-0.5,0.02)
			for x in [-0.44,0.44]:
				mark(JADE,x,0.38,0.28,0.45,0.23)

func bakery(id: int) -> void:
	match id:
		70:
			layer("d37a38",0,0.31)
			dot(RED,0,0,0.91)
			dot("ffda75",0,0,0.85,0.01)
			for i in 7:
				var p := Vector2.from_angle(i*TAU/7)*0.62
				dot("cf4438",p.x,p.y,0.16,0.02)
				mark("488d60",p.x*0.61,p.y*0.61,0.056,0.1,0.055,i,0.02)
			dot(RED,0,0,0.16,0.02)
		71:
			for part in [["ec9845",0,0.28,1.0],["78b94a",-0.28,0.12,1],
					[RED,-0.4,0.14,0.9],[COCOA,-0.57,0.3,0.96],["ec9845",-0.87,0.22,0.94]]:
				layer(part[0],part[1],part[2],part[3])
			slab(SUN,0.79,0.79,0.08,-0.56,0.15)
			for i in 13:
				var p := Vector2.from_angle(i*2.4)*sqrt(i/20.0)
				mark(MILK,p.x,p.y,0.035,0.077,0.035,i)
		72:
			profile(id,[[WOOD,0.14,1,1],["c96a32",0.52,1,0.77]])
			dot("b52c51",0,0,0.86)
			for i in range(-2,3):
				var v := i*0.32
				var d := sqrt(0.8-v*v)
				mark("ffbe6f",v,0,0.063,d,0.03,0,0.012)
				mark("ffd48b",0,v,d,0.063,0.03,0,0.023)
		73:
			layer("ffda61",0,0.87)
			layer("eda338",-0.87,0.11)
			for hole in [[-0.43,0.34,0.18],[0.26,0.52,0.29],[0.41,-0.46,0.17],[-0.26,-0.57,0.23],[-0.1,-0.09,0.1]]:
				dot("f19f37",hole[0],hole[1],hole[2])
			face("f19f37",0.35,-0.34,0.22,0.22,0.22)
			face("f19f37",-0.31,-0.57,0.14,0.14,0.14)
			panel("f19f37",0.19,-0.51,0.24,0.24,0.24)
			panel("f19f37",-0.54,-0.29,0.13,0.13,0.13)
		74:
			profile(id,[["ffcb87",0.26,1,0.99],["f59a55",0.23,0.99,0.78]])
			dot("fff2e4",0,0,0.73)
			dot("c93255",0,0,0.47,0.011)
			dot("ff8391",0.19,-0.19,0.087,0.022)
			for i in 10:
				var p := Vector2.from_angle(i*TAU/10)*0.62
				dot("fcb9b4",p.x,p.y,0.046,0.012)
		75:
			layer("ff845e",0,0.24)
			layer(MILK,-0.24,0.49,0.93)
			for x in [-0.72,-0.48,0.48,0.72]:
				mark("ffd1aa",x,0,0.037,0.63,0.025,-0.21)
			mark("21464a",0,0,0.25,0.65)
			face("21464a",0,-0.36,0.25,0.36)
		76:
			layer("31855c",0,0.65)
			dot("c2e680",0,0,0.94)
			dot("fa5961",0,0,0.84,0.012)
			for i in 12:
				var a := i*TAU/12
				mark(INK,sin(a)*0.58,cos(a)*0.58,0.037,0.073,0.036,a,0.024)
				slab("66bb63",0.064,0.026,0.6,-0.33,0.02,sin(a),cos(a),Vector3(0,a,0))
		77:
			for i in 7:
				layer(["ff98b3",INK,"ffeecc",INK,SUN,INK,"ff98b3"][i],-0.139*i,0.139)
			for i in 5:
				mark("f16c9b",i*0.37-0.74,0,0.06,0.58,0.05)
		78:
			layer("c5763b",0,0.58)
			dot("ffbb6a",0,0,0.95)
			for i in 58:
				var a := i*0.29
				var p := Vector2.from_angle(a)*(0.035+0.049*a)
				mark("96482a",p.x,p.y,0.06,0.045+0.0075*a,0.043,-a,0.012)
		79:
			profile(id,[["ba5928",0.13,1,1],["ffdb86",0.8,1,0.73],["ffe9b0",0.11,0.73,0.73]])
			dot(MILK,0,0,0.38)
			dot(RED,0,0,0.22,0.012)
			dot("ffbbb0",0.07,-0.07,0.054,0.024)

func stationery(id: int) -> void:
	match id:
		80:
			layer("328ea7",0,0.32)
			mark(MILK,0,0,0.93,0.61,0.09)
			for i in 8:
				var x := (i%4-1.5)*0.44
				var z := (i/4-0.5)*0.54
				dot([RED,"ff944a",SUN,JADE,SKY,"5058c1",LILAC,INK][i],x,z,0.184,0.011)
		81:
			layer("444e85",0,0.25)
			mark(SILVER,0,-0.53,0.58,0.46)
			mark(INK,0.28,-0.53,0.11,0.35,0.015,0,0.012)
			mark(MILK,0,0.53,0.73,0.42,0.04)
			mark(RED,0,0.24,0.7,0.1,0.02,0,0.012)
			grid(1,3,0,0.16,0.6,0.016,TEAL,0.62,0.012)
		82:
			layer("d5b686",0,0.2)
			for side in [-1,1]:
				for i in 7:
					mark(RED if i%2 else TEAL,(i-3)*0.277,side*0.58,0.078,0.058,0.01,0.36)
				mark("99594b",side*0.45,-0.12,0.55,0.021,0.02,side*0.61)
			dot("c94441",0,0.18,0.16,0.012)
		83:
			layer("528d93",0,1.63)
			for i in 3:
				var y := -0.31-i*0.51
				face("85c6bd",0,y,0.69,0.226)
				face(MILK,0,y+0.077,0.22,0.071,0.012,0.04)
				face(INK,0,y-0.085,0.29,0.038,0.025,0.045)
		84:
			layer("da4746",0,0.64)
			layer(COCOA,-0.64,0.11,0.94)
			dot(MILK,0,0.29,0.55)
			dot(RED,0,0.29,0.28,0.013)
			for i in 10:
				var a := i*TAU/10
				dot(COCOA,0.41*sin(a),0.29+0.41*cos(a),0.079,0.013)
			mark("88293c",0,-0.62,0.59,0.113,0.11)
			for x in [-0.51,0.51]:
				mark("98273d",x,-0.58,0.2,0.3,0.16,0,0.012)
		85:
			layer("3a4c6d",0,1.54)
			face(SILVER,0,-0.77,0.87,0.66,0.08)
			face(INK,0,-0.77,0.8,0.59,0.06,0.03)
			face(SUN,-0.21,-0.77,0.36,0.36,0.36,0.06)
			face(COCOA,-0.21,-0.77,0.18,0.18,0.18,0.09)
			face(SILVER,0.52,-0.77,0.063,0.28,0.05,0.08)
			for y in [-0.32,-1.21]:
				face(SILVER,-0.87,y,0.085,0.16,0.03,0.06)
		86:
			layer("ae6243",0,0.27)
			layer("7a4235",-0.27,0.19,0.85)
			slab(WOOD,0.39,0.39,0.14,-0.51,0.39)
			slab(COCOA,0.28,0.28,0.49,-0.81,0.28)
			slab("b83e47",0.47,0.47,0.39,-1.22,0.47)
			mark("ffe3b4",0,0,0.82,0.82,0.06)
			for i in 5:
				mark("a64c3c",0,i*0.21-0.42,0.63-i*0.057,0.044,0.04,0,0.013)
		87:
			layer(COCOA,0,0.25)
			mark("cd9256",0,0,0.92,0.6,0.04)
			for i in 3:
				var x := (i-1)*0.54
				var z := -0.12 if i==1 else 0.11
				mark([SUN,MILK,SKY][i],x,z,0.21,0.27,0.015,0.14-i*0.16,0.011)
				dot(RED,x,z-0.2,0.043,0.022)
		88:
			layer("a1adbf",0,0.58)
			layer(INK,-0.58,0.42,0.97)
			mark(INK,0,-0.14,0.86,0.69,0.07)
			mark("c2d2df",0,-0.14,0.79,0.61,0.06,0,0.012)
			mark(TEAL,-0.39,0.77,0.32,0.112)
			dot(JADE,0.68,0.77,0.093)
			face(INK,0,-0.51,0.79,0.117)
			face(MILK,0,-0.55,0.62,0.031,0.01,0.03)
		89:
			layer("efd7ad",0,1.59)
			face(COCOA,0,-0.62,0.81,0.47,0.14)
			face("43575c",0,-0.62,0.73,0.41,0.14,0.035)
			face("7cebbb",-0.42,-0.58,0.11,0.033,0.01,0.07)
			face(COCOA,0.32,-1.34,0.46,0.056)
			face(JADE,-0.65,-1.34,0.074,0.074,0.074)
			grid(2,7,1.54,0.18,0.046,0.05,COCOA)
			for i in 7:
				panel("a47654",i*0.15-0.46,-1.22,0.033,0.19)

func playroom(id: int) -> void:
	match id:
		90:
			layer(INK,0,1.89)
			var colors := [JADE,SUN,RED,SKY,MILK,"ffa047"]
			for i in 9:
				var x := (i%3-1)*0.63
				var z := (i/3-1)*0.615
				mark(colors[(i+i/3)%6],x,z,0.285,0.28,0.055)
				face(colors[(i*5+2)%6],x,z-0.945,0.284,0.277,0.047)
				panel(colors[(i+i/3+3)%6],x,z-0.945,0.284,0.277,0.047)
		91:
			layer(WOOD,0,0.22)
			for i in 7:
				var x := (i-3)*0.266
				mark([RED,"f68b3d",SUN,JADE,TEAL,SKY,LILAC][i],x,0,0.115,0.62-i*0.048,0.05)
				for z in [-0.24,0.24]:
					dot(MILK,x,z,0.035,0.012)
			for z in [-0.31,0.31]:
				slab(COCOA,0.89,0.081,0.15,-0.28,0.04,0,z)
		92:
			layer("51af6a",0,0.47)
			layer("337668",-0.47,0.23,0.96)
			mark(MILK,0,0,0.9,0.59,0.031)
			mark("51af6a",0,0,0.86,0.55,0.02,0,0.011)
			dot(MILK,0,0,0.26,0.022)
			dot("51af6a",0,0,0.22,0.033)
			mark(MILK,0,0,0.022,0.58,0.01,0,0.044)
			for x in [-0.77,0.77]:
				mark(MILK,x,0,0.12,0.26,0.02,0,0.022)
				mark("51af6a",x,0,0.08,0.22,0.01,0,0.033)
		93:
			layer("f46658",0,0.059)
			layer("d73d3b",-0.059,0.73)
			for x in [-0.63,0,0.63]:
				for z in [-0.31,0.31]:
					slab("ff8e69",0.212,0.212,0.07,0.015,0.212,x,z)
		94:
			layer(SUN,0,0.88)
			layer(INK,-0.88,0.14,0.92)
			for i in 5:
				face(INK,0.36*i-0.72,-0.33,0.15,0.19)
			for x in [-0.59,0.59]:
				wheel(x,-0.92,0.24)
			panel(INK,0,-0.34,0.55,0.212)
			panel(SILVER,0,-0.75,0.22,0.119)
			for z in [-0.42,0.42]:
				panel(MILK,z,-0.74,0.094,0.094,0.094)
			mark("ffdf90",0,0,0.41,0.23)
		95:
			layer("934731",0,0.39)
			mark("168277",0,0,0.89,0.56,0.04)
			for x in [-0.84,0,0.84]:
				for z in [-0.52,0.52]:
					dot(INK,x,z,0.083,0.012)
			for i in 3:
				for j in i+1:
					dot([SUN,RED,SKY,INK,MILK,RED][i*(i+1)/2+j],0.19+i*0.14,(j-i*0.5)*0.165,0.076,0.012)
			dot(MILK,-0.52,0,0.077,0.012)
			for x in [-0.77,0.77]:
				for z in [-0.48,0.48]:
					slab(COCOA,0.114,0.114,0.62,-0.69,0.06,x,z)
		96:
			layer(SUN,0,0.25)
			layer(COCOA,-0.25,0.21,0.93)
			dot(MILK,0,0,0.87)
			for i in 16:
				var a := i*TAU/16
				mark(INK,sin(a)*0.74,cos(a)*0.74,0.022,0.09 if i%4==0 else 0.052,0.012,a,0.012)
			for side in [-1,1]:
				mark(RED if side<0 else INK,side*0.147,side*0.274,0.095,0.313,0.089,0.49,0.024)
			dot(SUN,0,0,0.139,0.036)
		97:
			layer("a495ed",0,0.44)
			layer("6a5bb9",-0.44,0.14,0.95)
			mark(INK,0,-0.39,0.63,0.48,0.11)
			mark("8cc9bf",0,-0.39,0.51,0.37,0.053,0,0.012)
			mark(INK,-0.38,0.46,0.23,0.074)
			mark(INK,-0.38,0.46,0.074,0.23,0.02,0,0.01)
			dot(RED,0.25,0.57,0.115)
			dot(SUN,0.515,0.37,0.115)
		98:
			layer("b06737",0,0.46)
			layer(COCOA,-0.46,0.07)
			layer("96502e",-0.53,0.67)
			for x in [-0.7,0.7]:
				mark(SUN,x,0,0.087,0.66)
				face(SUN,x,-0.6,0.087,0.59)
			face(SUN,0,-0.52,0.21,0.23)
			face(COCOA,0,-0.52,0.069,0.085,0.06,0.04)
			panel(SUN,0,-0.69,0.27,0.06)
		99:
			layer("5852aa",0,0.52)
			mark(INK,0,0,0.91,0.59,0.07)
			for i in 3:
				var x := 0.12 if i==1 else 0.53
				dot([RED,JADE,SUN][i],x,(i-1)*0.31,0.182,0.012)
				dot(MILK,x,(i-1)*0.31,0.089,0.024)
			for side in [-1,1]:
				mark("f697aa",-0.55,side*0.27,0.064,0.237,0.06,side*0.4,0.012)
				for x in [-0.7,0.7]:
					slab(TEAL,0.094,0.094,0.8,-0.91,0.04,x,side*0.46)
			dot(SILVER,-0.22,0.18,0.078,0.012)
