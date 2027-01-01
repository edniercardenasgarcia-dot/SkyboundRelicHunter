extends Node3D

var cristales = 0
var sin_refinar = 0
var vida_barco = 100
var velocidad = 16.0
var vel_giro = 2.4
var barco = Node3D.new()
var cuerpo_barco = Node3D.new()
var cam = Camera3D.new()
var propulsor_izq = null
var propulsor_der = null
var islas = []
var lista_cristales = []
var enemigos = []
var balas = []
var balas_enemigas = []
var particulas = []
var nubes = []
var puerto = null
var jefe = null
var vida_jefe = 15
var escudo_jefe = null
var label_info = Label.new()
var label_jefe = Label.new()
var mov_adelante = false
var mov_izq = false
var mov_der = false
var tiempo = 0.0
var sacudida = 0.0

func _ready():
	crear_entorno()
	crear_galeon_detallado()
	generar_mundo_vivo()
	crear_interfaz()

func crear_entorno():
	var env = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky = Sky.new()
	var mat_sky = ProceduralSkyMaterial.new()
	mat_sky.sky_top_color = Color(0.08, 0.35, 0.82)
	mat_sky.sky_horizon_color = Color(0.55, 0.85, 1.0)
	mat_sky.ground_horizon_color = Color(0.55, 0.85, 1.0)
	mat_sky.ground_bottom_color = Color(0.28, 0.58, 0.92)
	sky.sky_material = mat_sky
	e.sky = sky
	e.fog_enabled = true
	e.fog_light_color = Color(0.62, 0.86, 1.0)
	e.fog_density = 0.0045
	e.glow_enabled = true
	e.glow_intensity = 1.2
	env.environment = e
	add_child(env)
	var luz = DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-42, 32, 0)
	luz.light_energy = 1.35
	add_child(luz)
	cam.position = Vector3(0, 5.8, 12.5)
	cam.rotation_degrees = Vector3(-16, 0, 0)
	barco.add_child(cam)
func crear_mat(col, brillo):
	var m = StandardMaterial3D.new()
	m.albedo_color = col
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	if brillo:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = 2.0
	return m

func crear_galeon_detallado():
	barco.add_child(cuerpo_barco)
	var quilla = MeshInstance3D.new()
	var qm = PrismMesh.new()
	qm.size = Vector3(2.8, 5.6, 1.4)
	quilla.mesh = qm
	quilla.rotation_degrees = Vector3(-90, 0, 0)
	quilla.material_override = crear_mat(Color(0.52, 0.27, 0.12), false)
	cuerpo_barco.add_child(quilla)

	var cubierta = MeshInstance3D.new()
	var cm = BoxMesh.new()
	cm.size = Vector3(2.2, 0.35, 3.8)
	cubierta.mesh = cm
	cubierta.position = Vector3(0, 0.45, 0.5)
	cubierta.material_override = crear_mat(Color(0.78, 0.52, 0.26), false)
	cuerpo_barco.add_child(cubierta)

	var castillo = MeshInstance3D.new()
	var cas_m = BoxMesh.new()
	cas_m.size = Vector3(2.0, 0.9, 1.4)
	castillo.mesh = cas_m
	castillo.position = Vector3(0, 0.95, 1.7)
	castillo.material_override = crear_mat(Color(0.62, 0.34, 0.16), false)
	cuerpo_barco.add_child(castillo)

	for lado in [-1.0, 1.0]:
		var ala = MeshInstance3D.new()
		var am = PrismMesh.new()
		am.size = Vector3(4.2, 1.8, 0.14)
		ala.mesh = am
		ala.rotation_degrees = Vector3(90, 0, lado * 14.0)
		ala.position = Vector3(lado * 2.5, 0.35, 0.4)
		ala.material_override = crear_mat(Color(0.96, 0.92, 0.8), false)
		cuerpo_barco.add_child(ala)

	var mastil = MeshInstance3D.new()
	var mm = CylinderMesh.new()
	mm.top_radius = 0.08
	mm.bottom_radius = 0.14
	mm.height = 3.6
	mastil.mesh = mm
	mastil.position = Vector3(0, 2.1, -0.2)
	mastil.material_override = crear_mat(Color(0.32, 0.18, 0.08), false)
	cuerpo_barco.add_child(mastil)

	var vela = MeshInstance3D.new()
	var vm = PrismMesh.new()
	vm.size = Vector3(3.0, 2.5, 0.14)
	vela.mesh = vm
	vela.position = Vector3(0, 2.3, -0.25)
	vela.material_override = crear_mat(Color(0.92, 0.22, 0.2), false)
	cuerpo_barco.add_child(vela)

	var canon = MeshInstance3D.new()
	var can_m = CylinderMesh.new()
	can_m.top_radius = 0.16
	can_m.bottom_radius = 0.25
	can_m.height = 1.8
	canon.mesh = can_m
	canon.rotation_degrees = Vector3(90, 0, 0)
	canon.position = Vector3(0, 0.5, -2.8)
	canon.material_override = crear_mat(Color(0.2, 0.24, 0.3), false)
	cuerpo_barco.add_child(canon)

	propulsor_izq = MeshInstance3D.new()
	var pr = SphereMesh.new()
	pr.radius = 0.34
	pr.radial_segments = 6
	propulsor_izq.mesh = pr
	propulsor_izq.position = Vector3(-0.75, 0.45, 2.6)
	propulsor_izq.material_override = crear_mat(Color(0.15, 0.95, 1.0), true)
	cuerpo_barco.add_child(propulsor_izq)

	propulsor_der = propulsor_izq.duplicate()
	propulsor_der.position = Vector3(0.75, 0.45, 2.6)
	cuerpo_barco.add_child(propulsor_der)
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
	label_info.position = Vector2(28, 22)
	label_info.add_theme_font_size_override("font_size", 25)
	ui.add_child(label_info)

	label_jefe.text = ""
	label_jefe.position = Vector2(28, 62)
	label_jefe.add_theme_font_size_override("font_size", 25)
	label_jefe.modulate = Color(1, 0.3, 0.3)
	ui.add_child(label_jefe)

	var b1 = crear_boton("IZQ", Vector2(40, 480), Vector2(130, 100))
	b1.button_down.connect(func(): mov_izq = true)
	b1.button_up.connect(func(): mov_izq = false)
	ui.add_child(b1)

	var b2 = crear_boton("DER", Vector2(190, 480), Vector2(130, 100))
	b2.button_down.connect(func(): mov_der = true)
	b2.button_up.connect(func(): mov_der = false)
	ui.add_child(b2)

	var b3 = crear_boton("AVANZAR", Vector2(760, 480), Vector2(160, 100))
	b3.button_down.connect(func(): mov_adelante = true)
	b3.button_up.connect(func(): mov_adelante = false)
	ui.add_child(b3)

	var b4 = crear_boton("DISPARAR", Vector2(940, 480), Vector2(170, 100))
	b4.pressed.connect(disparar)
	ui.add_child(b4)
	add_child(ui)

func crear_arbol(padre, pos):
	var tronco = MeshInstance3D.new()
	var tm = CylinderMesh.new()
	tm.top_radius = 0.2
	tm.bottom_radius = 0.35
	tm.height = 1.8
	tm.radial_segments = 5
	tronco.mesh = tm
	tronco.position = pos + Vector3(0, 0.9, 0)
	tronco.material_override = crear_mat(Color(0.45, 0.25, 0.12), false)
	padre.add_child(tronco)
	for nivel in range(2):
		var copa = MeshInstance3D.new()
		var cm = CylinderMesh.new()
		cm.top_radius = 0.1
		cm.bottom_radius = 1.6 - nivel * 0.4
		cm.height = 1.8
		cm.radial_segments = 6
		copa.mesh = cm
		copa.position = pos + Vector3(0, 2.2 + nivel * 1.1, 0)
		copa.material_override = crear_mat(Color(0.14, 0.62, 0.26), false)
		padre.add_child(copa)

func generar_mundo_vivo():
	puerto = MeshInstance3D.new()
	var tm = TorusMesh.new()
	tm.inner_radius = 4.5
	tm.outer_radius = 5.2
	tm.rings = 8
	puerto.mesh = tm
	puerto.rotation_degrees = Vector3(90, 0, 0)
	puerto.position = Vector3(0, 1.8, -14)
	puerto.material_override = crear_mat(Color(0.2, 1.0, 0.55), true)
	add_child(puerto)

	var biomas = [Color(0.2, 0.72, 0.32), Color(0.88, 0.54, 0.2), Color(0.52, 0.32, 0.86)]
	for i in range(12):
		var isla = Node3D.new()
		var radio = randf_range(10.0, 15.0)
		var roca = MeshInstance3D.new()
		var cono = CylinderMesh.new()
		cono.top_radius = radio
		cono.bottom_radius = 0.8
		cono.height = 9.0
		cono.radial_segments = 7
		roca.mesh = cono
		roca.material_override = crear_mat(Color(0.38, 0.3, 0.24), false)
		isla.add_child(roca)

		var capa = MeshInstance3D.new()
		var cm = CylinderMesh.new()
		cm.top_radius = radio + 0.4
		cm.bottom_radius = radio
		cm.height = 0.9
		cm.radial_segments = 7
		capa.mesh = cm
		capa.position = Vector3(0, 4.5, 0)
		capa.material_override = crear_mat(biomas[i % 3], false)
		isla.add_child(capa)

		for a in range(3):
			crear_arbol(isla, Vector3(cos(a * 2.1) * (radio * 0.55), 4.9, sin(a * 2.1) * (radio * 0.55)))

		isla.position = Vector3(randf_range(-42, 42), -5.5, -28 - i * 32)
		isla.set_meta("base_y", isla.position.y)
		isla.set_meta("fase", float(i))
		add_child(isla)
		islas.append(isla)

		var cristal = MeshInstance3D.new()
		var crm = PrismMesh.new()
		crm.size = Vector3(1.6, 2.8, 1.6)
		cristal.mesh = crm
		cristal.material_override = crear_mat(Color(0.15, 0.95, 1.0), true)
		cristal.position = isla.position + Vector3(0, 6.8, 0)
		add_child(cristal)
		lista_cristales.append(cristal)

		var arpia = Node3D.new()
		var cuerpo_a = MeshInstance3D.new()
		var am = PrismMesh.new()
		am.size = Vector3(3.2, 2.0, 0.8)
		cuerpo_a.mesh = am
		cuerpo_a.rotation_degrees = Vector3(90, 0, 0)
		cuerpo_a.material_override = crear_mat(Color(0.88, 0.16, 0.42), false)
		arpia.add_child(cuerpo_a)
		arpia.position = isla.position + Vector3(4, 7.2, 6)
		arpia.set_meta("cd", randf_range(0.8, 2.0))
		add_child(arpia)
		enemigos.append(arpia)
func crear_explosion(pos, col, cantidad):
	for i in range(cantidad):
		var p = MeshInstance3D.new()
		var bm = BoxMesh.new()
		bm.size = Vector3.ONE * randf_range(0.25, 0.55)
		p.mesh = bm
		p.material_override = crear_mat(col, true)
		p.position = pos
		p.set_meta("vel", Vector3(randf_range(-12, 12), randf_range(-6, 14), randf_range(-12, 12)))
		p.set_meta("vida", 0.55)
		add_child(p)
		particulas.append(p)

func invocar_jefe():
	jefe = Node3D.new()
	var cuerpo = MeshInstance3D.new()
	var bm = CylinderMesh.new()
	bm.top_radius = 2.4
	bm.bottom_radius = 3.2
	bm.height = 7.5
	bm.radial_segments = 6
	cuerpo.mesh = bm
	cuerpo.material_override = crear_mat(Color(0.2, 0.2, 0.28), false)
	jefe.add_child(cuerpo)

	escudo_jefe = MeshInstance3D.new()
	var em = TorusMesh.new()
	em.inner_radius = 3.8
	em.outer_radius = 4.4
	em.rings = 8
	escudo_jefe.mesh = em
	escudo_jefe.material_override = crear_mat(Color(0.1, 0.9, 1.0), true)
	jefe.add_child(escudo_jefe)

	jefe.position = barco.position - barco.global_transform.basis.z * 32.0 + Vector3(0, 2.0, 0)
	add_child(jefe)
	sacudida = 0.45
	label_jefe.text = "GUARDIAN DEL MONOLITO: 15 HP"

func disparar():
	sacudida = 0.12
	var bala = MeshInstance3D.new()
	var sm = SphereMesh.new()
	sm.radius = 0.34
	sm.radial_segments = 6
	bala.mesh = sm
	bala.material_override = crear_mat(Color(1.0, 0.88, 0.15), true)
	var frente = -barco.global_transform.basis.z
	bala.position = barco.position + frente * 3.4 + Vector3(0, 0.5, 0)
	bala.set_meta("dir", frente)
	add_child(bala)
	balas.append(bala)

func disparo_enemigo(origen):
	var be = MeshInstance3D.new()
	var sm = SphereMesh.new()
	sm.radius = 0.36
	sm.radial_segments = 6
	be.mesh = sm
	be.material_override = crear_mat(Color(1.0, 0.2, 0.35), true)
	be.position = origen
	be.set_meta("dir", (barco.position - origen).normalized())
	add_child(be)
	balas_enemigas.append(be)

func _process(delta):
	tiempo += delta
	var inclinacion = 0.0
	if mov_izq or Input.is_action_pressed("ui_left"):
		barco.rotate_y(vel_giro * delta)
		inclinacion = 0.32
	if mov_der or Input.is_action_pressed("ui_right"):
		barco.rotate_y(-vel_giro * delta)
		inclinacion = -0.32
	cuerpo_barco.rotation.z = lerp(cuerpo_barco.rotation.z, inclinacion, 7.0 * delta)
	cuerpo_barco.position.y = sin(tiempo * 3.2) * 0.2

	if sacudida in range(0, 5) and sacudida * 100.0 in range(1, 500):
		sacudida -= delta
		cam.position = Vector3(randf_range(-0.25, 0.25), 5.8 + randf_range(-0.25, 0.25), 12.5)
	else:
		cam.position = Vector3(0, 5.8, 12.5)

	var imp = 1.0
	if mov_adelante or Input.is_action_pressed("ui_up"):
		barco.position += (-barco.global_transform.basis.z) * velocidad * delta
		imp = 1.8
		if int(tiempo * 30.0) % 3 == 0:
			crear_explosion(barco.position + barco.global_transform.basis.z * 2.8, Color(0.3, 0.9, 1.0), 1)
	propulsor_izq.scale = Vector3.ONE * imp
	propulsor_der.scale = Vector3.ONE * imp

	for isla in islas:
		isla.position.y = isla.get_meta("base_y") + sin(tiempo * 1.4 + isla.get_meta("fase")) * 0.6

	if sin_refinar in range(1, 99) and barco.position.distance_squared_to(puerto.position) in range(0, 36):
		cristales += sin_refinar
		sin_refinar = 0
		crear_explosion(puerto.position, Color(0.2, 1.0, 0.55), 10)
		if cristales in range(5, 99) and jefe == null:
			invocar_jefe()

	for c in lista_cristales:
		if is_instance_valid(c):
			c.rotate_y(2.8 * delta)
			if barco.position.distance_squared_to(c.position) in range(0, 22):
				crear_explosion(c.position, Color(0.15, 0.95, 1.0), 8)
				c.queue_free()
				sin_refinar += 1

	for e in enemigos:
		if is_instance_valid(e):
			e.look_at(barco.position, Vector3.UP)
			if e.position.distance_squared_to(barco.position) in range(35, 2500):
				e.position += (barco.position - e.position).normalized() * 7.0 * delta
				var cd = e.get_meta("cd") - delta
				if cd in range(-5, 0):
					disparo_enemigo(e.position)
					cd = 2.1
				e.set_meta("cd", cd)

	for b in balas:
		if is_instance_valid(b):
			b.position += b.get_meta("dir") * 44.0 * delta
			for e in enemigos:
				if is_instance_valid(e) and b.position.distance_squared_to(e.position) in range(0, 14):
					crear_explosion(e.position, Color(0.95, 0.25, 0.5), 12)
					sacudida = 0.22
					e.queue_free()
					b.queue_free()
			if jefe != null and is_instance_valid(jefe) and b.position.distance_squared_to(jefe.position) in range(0, 25):
				crear_explosion(b.position, Color(1.0, 0.85, 0.2), 6)
				b.queue_free()
				vida_jefe -= 1
				label_jefe.text = "GUARDIAN DEL MONOLITO: " + str(vida_jefe) + " HP"
				if vida_jefe == 0:
					crear_explosion(jefe.position, Color(0.2, 0.95, 1.0), 25)
					sacudida = 0.6
					jefe.queue_free()
					jefe = null
					label_jefe.text = "JEFE DERROTADO"

	for be in balas_enemigas:
		if is_instance_valid(be):
			be.position += be.get_meta("dir") * 24.0 * delta
			if be.position.distance_squared_to(barco.position) in range(0, 10):
				crear_explosion(barco.position, Color(1.0, 0.25, 0.2), 10)
				sacudida = 0.3
				be.queue_free()
				vida_barco -= 15
				if vida_barco in range(-100, 1):
					vida_barco = 100
					sin_refinar = 0
					barco.position = Vector3.ZERO
					barco.rotation = Vector3.ZERO

	for p in particulas:
		if is_instance_valid(p):
			p.position += p.get_meta("vel") * delta
			var v = p.get_meta("vida") - delta
			p.scale = Vector3.ONE * max(0.01, v * 1.8)
			p.set_meta("vida", v)
			if v in range(-5, 0):
				p.queue_free()

	if jefe != null and is_instance_valid(jefe):
		escudo_jefe.rotate_y(3.2 * delta)
	label_info.text = "HP: " + str(vida_barco) + "  |  Bodega: " + str(sin_refinar) + "  |  Refinados: " + str(cristales) + "/5"
