extends Node3D

var cristales = 0
var velocidad = 12.0
var vel_giro = 2.2
var barco = Node3D.new()
var propulsor_izq = null
var propulsor_der = null
var islas = []
var lista_cristales = []
var enemigos = []
var balas = []
var jefe = null
var vida_jefe = 10
var escudo_jefe = null
var label_cristales = Label.new()
var label_jefe = Label.new()
var mov_adelante = false
var mov_izq = false
var mov_der = false

func _ready():
	crear_entorno()
	crear_barco_low_poly()
	generar_mundo()
	crear_interfaz()

func crear_entorno():
	var env = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky = Sky.new()
	var mat_sky = ProceduralSkyMaterial.new()
	mat_sky.sky_top_color = Color(0.18, 0.45, 0.85)
	mat_sky.sky_horizon_color = Color(0.65, 0.85, 0.98)
	sky.sky_material = mat_sky
	e.sky = sky
	e.glow_enabled = true
	e.glow_intensity = 0.9
	env.environment = e
	add_child(env)
	var luz = DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-48, 35, 0)
	luz.light_energy = 1.2
	add_child(luz)
	var cam = Camera3D.new()
	cam.position = Vector3(0, 6.5, 13.5)
	cam.rotation_degrees = Vector3(-20, 0, 0)
	barco.add_child(cam)
func crear_mat(col, brillo):
	var m = StandardMaterial3D.new()
	m.albedo_color = col
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	if brillo:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = 1.6
	return m

func crear_barco_low_poly():
	var casco = MeshInstance3D.new()
	var pm = PrismMesh.new()
	pm.size = Vector3(2.2, 4.2, 1.1)
	casco.mesh = pm
	casco.rotation_degrees = Vector3(-90, 0, 0)
	casco.material_override = crear_mat(Color(0.58, 0.34, 0.16), false)
	barco.add_child(casco)

	var cubierta = MeshInstance3D.new()
	var cm = BoxMesh.new()
	cm.size = Vector3(1.5, 0.25, 2.6)
	cubierta.mesh = cm
	cubierta.position = Vector3(0, 0.45, 0.4)
	cubierta.material_override = crear_mat(Color(0.76, 0.52, 0.28), false)
	barco.add_child(cubierta)

	var mastil = MeshInstance3D.new()
	var mm = CylinderMesh.new()
	mm.top_radius = 0.08
	mm.bottom_radius = 0.12
	mm.height = 3.2
	mastil.mesh = mm
	mastil.position = Vector3(0, 1.8, 0.1)
	mastil.material_override = crear_mat(Color(0.35, 0.2, 0.1), false)
	barco.add_child(mastil)

	var vela = MeshInstance3D.new()
	var vm = PrismMesh.new()
	vm.size = Vector3(2.4, 2.2, 0.12)
	vela.mesh = vm
	vela.position = Vector3(0, 2.2, 0.05)
	vela.material_override = crear_mat(Color(0.96, 0.92, 0.82), false)
	barco.add_child(vela)

	var globo = MeshInstance3D.new()
	var gm = CapsuleMesh.new()
	gm.radius = 0.85
	gm.height = 4.6
	gm.radial_segments = 8
	globo.mesh = gm
	globo.rotation_degrees = Vector3(90, 0, 0)
	globo.position = Vector3(0, 3.8, 0.3)
	globo.material_override = crear_mat(Color(0.88, 0.24, 0.22), false)
	barco.add_child(globo)

	var canon = MeshInstance3D.new()
	var can_m = CylinderMesh.new()
	can_m.top_radius = 0.14
	can_m.bottom_radius = 0.22
	can_m.height = 1.4
	canon.mesh = can_m
	canon.rotation_degrees = Vector3(90, 0, 0)
	canon.position = Vector3(0, 0.45, -2.1)
	canon.material_override = crear_mat(Color(0.25, 0.28, 0.32), false)
	barco.add_child(canon)

	propulsor_izq = MeshInstance3D.new()
	var pr_m = SphereMesh.new()
	pr_m.radius = 0.28
	pr_m.radial_segments = 6
	propulsor_izq.mesh = pr_m
	propulsor_izq.position = Vector3(-0.7, 0.3, 1.8)
	propulsor_izq.material_override = crear_mat(Color(0.2, 0.85, 1.0), true)
	barco.add_child(propulsor_izq)

	propulsor_der = propulsor_izq.duplicate()
	propulsor_der.position = Vector3(0.7, 0.3, 1.8)
	barco.add_child(propulsor_der)
	add_child(barco)
func crear_boton(texto, pos, tam):
	var b = Button.new()
	b.text = texto
	b.position = pos
	b.size = tam
	b.add_theme_font_size_override("font_size", 24)
	return b

func crear_interfaz():
	var ui = CanvasLayer.new()
	label_cristales.text = "Cristales: 0 / 5 (Jefe)"
	label_cristales.position = Vector2(30, 25)
	label_cristales.add_theme_font_size_override("font_size", 28)
	ui.add_child(label_cristales)

	label_jefe.text = ""
	label_jefe.position = Vector2(30, 68)
	label_jefe.add_theme_font_size_override("font_size", 26)
	label_jefe.modulate = Color(1, 0.3, 0.3)
	ui.add_child(label_jefe)

	var btn_izq = crear_boton("IZQ", Vector2(40, 480), Vector2(130, 100))
	btn_izq.button_down.connect(func(): mov_izq = true)
	btn_izq.button_up.connect(func(): mov_izq = false)
	ui.add_child(btn_izq)

	var btn_der = crear_boton("DER", Vector2(190, 480), Vector2(130, 100))
	btn_der.button_down.connect(func(): mov_der = true)
	btn_der.button_up.connect(func(): mov_der = false)
	ui.add_child(btn_der)

	var btn_av = crear_boton("AVANZAR", Vector2(760, 480), Vector2(160, 100))
	btn_av.button_down.connect(func(): mov_adelante = true)
	btn_av.button_up.connect(func(): mov_adelante = false)
	ui.add_child(btn_av)

	var btn_disp = crear_boton("DISPARAR", Vector2(940, 480), Vector2(170, 100))
	btn_disp.pressed.connect(disparar)
	ui.add_child(btn_disp)
	add_child(ui)

func generar_mundo():
	for i in range(8):
		var isla = Node3D.new()
		var roca = MeshInstance3D.new()
		var cono = CylinderMesh.new()
		cono.top_radius = 5.0
		cono.bottom_radius = 0.4
		cono.height = 4.0
		cono.radial_segments = 7
		roca.mesh = cono
		roca.material_override = crear_mat(Color(0.45, 0.36, 0.28), false)
		isla.add_child(roca)

		var cesped = MeshInstance3D.new()
		var cm = CylinderMesh.new()
		cm.top_radius = 5.2
		cm.bottom_radius = 5.0
		cm.height = 0.5
		cm.radial_segments = 7
		cesped.mesh = cm
		cesped.position = Vector3(0, 2.0, 0)
		cesped.material_override = crear_mat(Color(0.22, 0.72, 0.34), false)
		isla.add_child(cesped)

		isla.position = Vector3(randf_range(-32, 32), -2.5, -18 - i * 24)
		add_child(isla)
		islas.append(isla)

		var cristal = MeshInstance3D.new()
		var crm = PrismMesh.new()
		crm.size = Vector3(1.0, 1.8, 1.0)
		cristal.mesh = crm
		cristal.material_override = crear_mat(Color(0.15, 0.92, 1.0), true)
		cristal.position = isla.position + Vector3(0, 3.6, 0)
		add_child(cristal)
		lista_cristales.append(cristal)

		var arpia = MeshInstance3D.new()
		var am = PrismMesh.new()
		am.size = Vector3(2.2, 1.4, 0.5)
		arpia.mesh = am
		arpia.rotation_degrees = Vector3(90, 0, 0)
		arpia.material_override = crear_mat(Color(0.68, 0.2, 0.85), false)
		arpia.position = isla.position + Vector3(3.5, 3.8, 0)
		add_child(arpia)
		enemigos.append(arpia)
func invocar_jefe():
	jefe = Node3D.new()
	var cuerpo = MeshInstance3D.new()
	var bm = CylinderMesh.new()
	bm.top_radius = 1.8
	bm.bottom_radius = 2.4
	bm.height = 5.5
	bm.radial_segments = 6
	cuerpo.mesh = bm
	cuerpo.material_override = crear_mat(Color(0.24, 0.24, 0.32), false)
	jefe.add_child(cuerpo)

	escudo_jefe = MeshInstance3D.new()
	var em = TorusMesh.new()
	em.inner_radius = 2.8
	em.outer_radius = 3.3
	em.rings = 8
	escudo_jefe.mesh = em
	escudo_jefe.material_override = crear_mat(Color(0.1, 0.9, 1.0), true)
	jefe.add_child(escudo_jefe)

	jefe.position = barco.position - barco.global_transform.basis.z * 28.0 + Vector3(0, 1.5, 0)
	add_child(jefe)
	label_jefe.text = "GUARDIAN DEL MONOLITO: 10 HP"

func disparar():
	var bala = MeshInstance3D.new()
	var sm = SphereMesh.new()
	sm.radius = 0.28
	sm.radial_segments = 6
	bala.mesh = sm
	bala.material_override = crear_mat(Color(1.0, 0.88, 0.15), true)
	var frente = -barco.global_transform.basis.z
	bala.position = barco.position + frente * 2.5 + Vector3(0, 0.45, 0)
	bala.set_meta("dir", frente)
	add_child(bala)
	balas.append(bala)

func _process(delta):
	if mov_izq or Input.is_action_pressed("ui_left"):
		barco.rotate_y(vel_giro * delta)
	if mov_der or Input.is_action_pressed("ui_right"):
		barco.rotate_y(-vel_giro * delta)

	var impulso = 0.28
	if mov_adelante or Input.is_action_pressed("ui_up"):
		var frente = -barco.global_transform.basis.z
		barco.position += frente * velocidad * delta
		impulso = 0.45

	propulsor_izq.scale = Vector3.ONE * (impulso / 0.28)
	propulsor_der.scale = Vector3.ONE * (impulso / 0.28)

	for c in lista_cristales:
		if is_instance_valid(c):
			c.rotate_y(2.5 * delta)
			if barco.position.distance_squared_to(c.position) in range(0, 14):
				c.queue_free()
				cristales += 1
				label_cristales.text = "Cristales: " + str(cristales) + " / 5 (Jefe)"
				if cristales == 5 and jefe == null:
					invocar_jefe()

	for b in balas:
		if is_instance_valid(b):
			b.position += b.get_meta("dir") * 38.0 * delta
			for e in enemigos:
				if is_instance_valid(e) and b.position.distance_squared_to(e.position) in range(0, 10):
					e.queue_free()
					b.queue_free()
			if jefe != null and is_instance_valid(jefe):
				if b.position.distance_squared_to(jefe.position) in range(0, 18):
					b.queue_free()
					vida_jefe -= 1
					label_jefe.text = "GUARDIAN DEL MONOLITO: " + str(vida_jefe) + " HP"
					if vida_jefe == 0:
						jefe.queue_free()
						jefe = null
						label_jefe.text = "JEFE DERROTADO"

	if jefe != null and is_instance_valid(jefe):
		escudo_jefe.rotate_y(3.0 * delta)
