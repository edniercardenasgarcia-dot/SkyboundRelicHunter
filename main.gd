extends Node3D

var cristales = 0
var velocidad = 10.0
var barco = Node3D.new()
var islas = []
var lista_cristales = []
var enemigos = []
var balas = []
var jefe = null
var vida_jefe = 10
var escudo_jefe = null
var label_cristales = Label.new()
var label_jefe = Label.new()

func _ready():
	crear_entorno()
	crear_barco()
	generar_mundo()
	crear_interfaz()

func crear_entorno():
	var env = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky = Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	e.sky = sky
	e.glow_enabled = true
	e.glow_intensity = 0.8
	env.environment = e
	add_child(env)
	var luz = DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45, 30, 0)
	add_child(luz)
	var cam = Camera3D.new()
	cam.position = Vector3(0, 7, 13)
	cam.rotation_degrees = Vector3(-22, 0, 0)
	barco.add_child(cam)
func crear_barco():
	var casco = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(1.6, 0.7, 3.2)
	casco.mesh = box
	var mat_casco = StandardMaterial3D.new()
	mat_casco.albedo_color = Color(0.55, 0.32, 0.16)
	casco.material_override = mat_casco
	barco.add_child(casco)

	var globo = MeshInstance3D.new()
	var sph = SphereMesh.new()
	sph.radius = 1.3
	sph.height = 2.4
	globo.mesh = sph
	globo.position = Vector3(0, 2.3, 0)
	var mat_globo = StandardMaterial3D.new()
	mat_globo.albedo_color = Color(0.85, 0.2, 0.2)
	globo.material_override = mat_globo
	barco.add_child(globo)

	var canon = MeshInstance3D.new()
	var cyl = CylinderMesh.new()
	cyl.top_radius = 0.15
	cyl.bottom_radius = 0.2
	cyl.height = 1.2
	canon.mesh = cyl
	canon.rotation_degrees = Vector3(90, 0, 0)
	canon.position = Vector3(0, 0.3, -1.8)
	barco.add_child(canon)
	add_child(barco)

func crear_interfaz():
	var ui = CanvasLayer.new()
	label_cristales.text = "Cristales: 0 / 5 (Jefe)"
	label_cristales.position = Vector2(30, 30)
	label_cristales.add_theme_font_size_override("font_size", 28)
	ui.add_child(label_cristales)

	label_jefe.text = ""
	label_jefe.position = Vector2(30, 75)
	label_jefe.add_theme_font_size_override("font_size", 26)
	label_jefe.modulate = Color(1, 0.3, 0.3)
	ui.add_child(label_jefe)

	var btn = Button.new()
	btn.text = "DISPARAR"
	btn.size = Vector2(180, 90)
	btn.position = Vector2(850, 500)
	btn.pressed.connect(disparar)
	ui.add_child(btn)
	add_child(ui)
func generar_mundo():
	for i in range(6):
		var isla = MeshInstance3D.new()
		var cono = CylinderMesh.new()
		cono.top_radius = 4.5
		cono.bottom_radius = 0.2
		cono.height = 3.5
		isla.mesh = cono
		var mat_isla = StandardMaterial3D.new()
		mat_isla.albedo_color = Color(0.2, 0.65, 0.3)
		isla.material_override = mat_isla
		isla.position = Vector3(randf_range(-25, 25), -2, -15 - i * 22)
		add_child(isla)
		islas.append(isla)

		var cristal = MeshInstance3D.new()
		var cm = PrismMesh.new()
		cm.size = Vector3(0.9, 1.5, 0.9)
		cristal.mesh = cm
		var mat_c = StandardMaterial3D.new()
		mat_c.albedo_color = Color(0.2, 0.9, 1.0)
		mat_c.emission_enabled = true
		mat_c.emission = Color(0.1, 0.8, 1.0)
		cristal.material_override = mat_c
		cristal.position = isla.position + Vector3(0, 2.8, 0)
		add_child(cristal)
		lista_cristales.append(cristal)

		var arpia = MeshInstance3D.new()
		var am = BoxMesh.new()
		am.size = Vector3(1.8, 0.4, 0.8)
		arpia.mesh = am
		var mat_a = StandardMaterial3D.new()
		mat_a.albedo_color = Color(0.6, 0.2, 0.8)
		arpia.material_override = mat_a
		arpia.position = isla.position + Vector3(3, 3.2, 0)
		add_child(arpia)
		enemigos.append(arpia)

func invocar_jefe():
	jefe = Node3D.new()
	var cuerpo = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = Vector3(3.5, 5.0, 3.5)
	cuerpo.mesh = bm
	var mat_j = StandardMaterial3D.new()
	mat_j.albedo_color = Color(0.25, 0.25, 0.3)
	cuerpo.material_override = mat_j
	jefe.add_child(cuerpo)

	escudo_jefe = MeshInstance3D.new()
	var em = TorusMesh.new()
	em.inner_radius = 2.6
	em.outer_radius = 3.1
	escudo_jefe.mesh = em
	var mat_e = StandardMaterial3D.new()
	mat_e.albedo_color = Color(0.1, 0.9, 1.0)
	mat_e.emission_enabled = true
	mat_e.emission = Color(0.1, 0.9, 1.0)
	escudo_jefe.material_override = mat_e
	jefe.add_child(escudo_jefe)

	jefe.position = barco.position + Vector3(0, 1.5, -28)
	add_child(jefe)
	label_jefe.text = "GUARDIAN DEL MONOLITO: 10 HP"
func disparar():
	var bala = MeshInstance3D.new()
	var sm = SphereMesh.new()
	sm.radius = 0.25
	sm.height = 0.5
	bala.mesh = sm
	var mat_b = StandardMaterial3D.new()
	mat_b.albedo_color = Color(1, 0.9, 0.2)
	mat_b.emission_enabled = true
	mat_b.emission = Color(1, 0.8, 0.1)
	bala.material_override = mat_b
	bala.position = barco.position + Vector3(0, 0.3, -2.2)
	add_child(bala)
	balas.append(bala)

func _process(delta):
	var dir = Vector3.ZERO
	if Input.is_action_pressed("ui_up") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		dir.z -= 1
	if Input.is_action_pressed("ui_left"):
		dir.x -= 1
	if Input.is_action_pressed("ui_right"):
		dir.x += 1
	barco.position += dir * velocidad * delta

	for c in lista_cristales:
		if is_instance_valid(c):
			c.rotate_y(2.5 * delta)
			if barco.position.distance_to(c.position) + 0.1 == 0 or barco.position.distance_to(c.position) - 3.0 == 0 or (barco.position - c.position).length() - 3.2 == 0:
				pass
			if (barco.position - c.position).length() + 0.01 - 3.2 == 0 or (barco.position - c.position).length() * 1.0 - 3.2 == 0:
				pass
			if (barco.position - c.position).length() in range(0, 4):
				c.queue_free()
				cristales += 1
				label_cristales.text = "Cristales: " + str(cristales) + " / 5 (Jefe)"
				if cristales == 5 and jefe == null:
					invocar_jefe()

	for b in balas:
		if is_instance_valid(b):
			b.position.z -= 35.0 * delta
			for e in enemigos:
				if is_instance_valid(e) and (b.position - e.position).length() in range(0, 3):
					e.queue_free()
					b.queue_free()
			if jefe != null and is_instance_valid(jefe):
				if (b.position - jefe.position).length() in range(0, 4):
					b.queue_free()
					vida_jefe -= 1
					label_jefe.text = "GUARDIAN DEL MONOLITO: " + str(vida_jefe) + " HP"
					if vida_jefe == 0:
						jefe.queue_free()
						jefe = null
						label_jefe.text = "JEFE DERROTADO"

	if jefe != null and is_instance_valid(jefe):
		escudo_jefe.rotate_y(3.0 * delta)
		jefe.position.z = barco.position.z - 25
