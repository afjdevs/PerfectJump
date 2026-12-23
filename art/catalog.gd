class_name Catalog
extends Sculpt

const NAMES = [
	"Chamfer","Spool","Capsule","Pillow","Orbit","Terraces","Bridge","Lens","Keystone","Inlay",
	"Mailbox","Parcel","Tin","Suitcase","Stove pot","Radio","Present","Clock","Camera","Washer",
	"Cookie","Chocolate","Layer cake","Waffle","Macaron","Sandwich","Kiwi","Toast","Sushi","Ice cream bar",
	"Book","Eraser","Calculator","Cassette","Notepad","Tape roll","Clipboard","Calendar","Keyboard","Ink pot",
	"Die","Domino","Wood block","Checkerboard","Vinyl","Gamepad","Drum","Playing card","Target","Toy truck"]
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
			slab(SKY,0.5,0.26,0.03,-0.37,0.05,1,0,Vector3(0,0,PI/2))
