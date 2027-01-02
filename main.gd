extends Node3D

var cristales = 0
var sin_refinar = 0
var vida_barco = 100
var max_vida = 100
var velocidad = 18.0
var vel_giro = 2.5
var disparo_triple = false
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
var vida_jefe = 18
var escudo_jefe = null
var label_info = Label.new()
var label_jefe = Label.new()
var panel_cartas = Panel.new()
var mov_adelante = false
var mov_izq = false
var mov_der = false
var pausado = false
var tiempo = 0.0
var sacudida = 0.0

func _ready():
	crear_entorno_epico()
	crear_navio_estilizado()
	generar_archipielago()
	crear_interfaz_gamer()

func crear_entorno_epico():
	var env = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky = Sky.new()
	var mat_sky = ProceduralSkyMaterial.new()
	mat_sky.sky_top_color = Color(0.14, 0.22, 0.52)
	mat_sky.sky_horizon_color = Color(0.95, 0.62, 0.38)
	mat_sky.ground_horizon_color = Color(0.95, 0.62, 0.38)
	mat_sky.ground_bottom_color = Color(0.32, 0.25, 0.48)
	mat_sky.sun_angle_max = 35.0
	sky.sky_material = mat_sky
	e.sky = sky
	e.fog_enabled = true
	e.fog_light_color = Color(0.92, 0.68, 0.52)
	e.fog_density = 0.0055
	e.glow_enabled = true
	e.glow_intensity = 1.4
	env.environment = e
	add_child(env)
	var sol = DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-28, 42, 0)
	sol.light_color = Color(1.0, 0.88, 0.72)
	sol.light_energy = 1.6
	sol.shadow_enabled = true
	add_child(sol)
	cam.position = Vector3(0, 4.4, 10.5)
	cam.rotation_degrees = Vector3(-12, 0, 0)
	barco.add_child(cam)
func crear_mat(col, brillo, metal):
	var m = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.35 if metal else 0.75
	m.metallic = 0.7 if metal else 0.05
	if brillo:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = 2.2
	return m

func crear_navio_estilizado():
	barco.add_child(cuerpo_barco)
	var casco = MeshInstance3D.new()
	var cm = CapsuleMesh.new()
	cm.radius = 1.15
	cm.height = 5.8
	cm.radial_segments = 10
	casco.mesh = cm
	casco.rotation_degrees = Vector3(90, 0, 0)
	casco.scale = Vector3(1.1, 1.0, 0.65)
	casco.material_override = crear_mat(Color(0.42, 0.2, 0.1), false, false)
	cuerpo_barco.add_child(casco)

	var borde_oro = MeshInstance3D.new()
	var bm = TorusMesh.new()
	bm.inner_radius = 1.05
	bm.outer_radius = 1.22
	bm.rings = 10
	borde_oro.mesh = bm
	borde_oro.rotation_degrees = Vector3(90, 0, 0)
	borde_oro.scale = Vector3(1.1, 2.3, 0.4)
	borde_oro.position = Vector3(0, 0.25, 0)
	borde_oro.material_override = crear_mat(Color(0.95, 0.75, 0.2), false, true)
	cuerpo_barco.add_child(borde_oro)

	var cabina = MeshInstance3D.new()
	var cab_m = BoxMesh.new()
	cab_m.size = Vector3(1.5, 0.85, 1.6)
	cabina.mesh = cab_m
	cabina.position = Vector3(0, 0.65, 1.4)
	cabina.material_override = crear_mat(Color(0.55, 0.28, 0.14), false, false)
	cuerpo_barco.add_child(cabina)

	for lado in [-1.0, 1.0]:
		var ala = MeshInstance3D.new()
		var am = BoxMesh.new()
		am.size = Vector3(3.6, 0.08, 1.3)
		ala.mesh = am
		ala.rotation_degrees = Vector3(0, lado * -18.0, lado * 10.0)
		ala.position = Vector3(lado * 2.2, 0.35, 0.2)
		ala.material_override = crear_mat(Color(0.96, 0.92, 0.82), false, false)
		cuerpo_barco.add_child(ala)

	var mastil = MeshInstance3D.new()
	var mm = CylinderMesh.new()
	mm.top_radius = 0.07
	mm.bottom_radius = 0.12
	mm.height = 3.5
	mastil.mesh = mm
	mastil.position = Vector3(0, 1.9, -0.3)
	mastil.material_override = crear_mat(Color(0.28, 0.15, 0.07), false, false)
	cuerpo_barco.add_child(mastil)

	var vela = MeshInstance3D.new()
	var vm = BoxMesh.new()
	vm.size = Vector3(2.8, 2.1, 0.08)
	vela.mesh = vm
	vela.position = Vector3(0, 2.2, -0.35)
	vela.material_override = crear_mat(Color(0.88, 0.18, 0.22), false, false)
	cuerpo_barco.add_child(vela)

	var canon = MeshInstance3D.new()
	var can_m = CylinderMesh.new()
	can_m.top_radius = 0.16
	can_m.bottom_radius = 0.24
	can_m.height = 1.6
	canon.mesh = can_m
	canon.rotation_degrees = Vector3(90, 0, 0)
	canon.position = Vector3(0, 0.4, -2.9)
	canon.material_override = crear_mat(Color(0.25, 0.28, 0.34), false, true)
	cuerpo_barco.add_child(canon)

	propulsor_izq = MeshInstance3D.new()
	var pr = SphereMesh.new()
	pr.radius = 0.32
	pr.radial_segments = 8
	propulsor_izq.mesh = pr
	propulsor_izq.position = Vector3(-0.65, 0.35, 2.7)
	propulsor_izq.material_override = crear_mat(Color(0.15, 0.95, 1.0), true, false)
	cuerpo_barco.add_child(propulsor_izq)

	propulsor_der = propulsor_izq.duplicate()
	propulsor_der.position = Vector3(0.65, 0.35, 2.7)
	cuerpo_barco.add_child(propulsor_der)
	add_child(barco)
func crear_boton(texto, pos, tam, col):
	var b = Button.new()
	b.text = texto
	b.position = pos
	b.size = tam
	b.modulate = col
	b.add_theme_font_size_override("font_size", 24)
	return b

func crear_interfaz_gamer():
	var ui = CanvasLayer.new()
	label_info.position = Vector2(28, 22)
	label_info.add_theme_font_size_override("font_size", 26)
	ui.add_child(label_info)

	label_jefe.text = ""
	label_jefe.position = Vector2(28, 62)
	label_jefe.add_theme_font_size_override("font_size", 26)
	label_jefe.modulate = Color(1, 0.3, 0.3)
	ui.add_child(label_jefe)

	var b1 = crear_boton("IZQ", Vector2(35, 485), Vector2(125, 95), Color(0.8, 0.9, 1.0, 0.72))
	b1.button_down.connect(func(): mov_izq = true)
	b1.button_up.connect(func(): mov_izq = false)
	ui.add_child(b1)

	var b2 = crear_boton("DER", Vector2(180, 485), Vector2(125, 95), Color(0.8, 0.9, 1.0, 0.72))
	b2.button_down.connect(func(): mov_der = true)
	b2.button_up.connect(func(): mov_der = false)
	ui.add_child(b2)

	var b3 = crear_boton("TURBO", Vector2(770, 485), Vector2(150, 95), Color(0.4, 0.95, 1.0, 0.78))
	b3.button_down.connect(func(): mov_adelante = true)
	b3.button_up.connect(func(): mov_adelante = false)
	ui.add_child(b3)

	var b4 = crear_boton("FUEGO", Vector2(940, 485), Vector2(160, 95), Color(1.0, 0.55, 0.35, 0.85))
	b4.pressed.connect(disparar)
	ui.add_child(b4)

	panel_cartas.position = Vector2(220, 140)
	panel_cartas.size = Vector2(700, 320)
	panel_cartas.visible = false
	var titulo = Label.new()
	titulo.text = "ELIGE UNA MEJORA ROGUELITE"
	titulo.position = Vector2(165, 25)
	titulo.add_theme_font_size_override("font_size", 26)
	panel_cartas.add_child(titulo)

	var c1 = crear_boton("CANON TRIPLE", Vector2(40, 100), Vector2(190, 160), Color(1, 0.85, 0.3, 1))
	c1.pressed.connect(func(): elegir_mejora(1))
	panel_cartas.add_child(c1)

	var c2 = crear_boton("MOTOR TURBO", Vector2(255, 100), Vector2(190, 160), Color(0.3, 0.95, 1, 1))
	c2.pressed.connect(func(): elegir_mejora(2))
	panel_cartas.add_child(c2)

	var c3 = crear_boton("REPARAR +50 HP", Vector2(470, 100), Vector2(190, 160), Color(0.3, 1, 0.5, 1))
	c3.pressed.connect(func(): elegir_mejora(3))
	panel_cartas.add_child(c3)

	ui.add_child(panel_cartas)
	add_child(ui)

func elegir_mejora(tipo):
	if tipo == 1:
		disparo_triple = true
	elif tipo == 2:
		velocidad += 6.0
	elif tipo == 3:
		vida_barco = min(max_vida, vida_barco + 50)
	panel_cartas.visible = false
	pausado = false

func generar_archipielago():
	puerto = MeshInstance3D.new()
	var tm = TorusMesh.new()
	tm.inner_radius = 4.6
	tm.outer_radius = 5.4
	tm.rings = 12
	puerto.mesh = tm
	puerto.rotation_degrees = Vector3(90, 0, 0)
	puerto.position = Vector3(0, 1.8, -14)
	puerto.material_override = crear_mat(Color(0.2, 1.0, 0.6), true, false)
	add_child(puerto)

	var escena_isla = load("res://modelos/isla.glb") if ResourceLoader.exists("res://modelos/isla.glb") else null
	var biomas = [Color(0.22, 0.72, 0.34), Color(0.88, 0.52, 0.24), Color(0.55, 0.34, 0.88)]

	for i in range(12):
		var isla = Node3D.new()
		var radio = randf_range(11.0, 16.0)
		var roca = MeshInstance3D.new()
		var cono = CylinderMesh.new()
		cono.top_radius = radio
		cono.bottom_radius = 0.9
		cono.height = 10.0
		cono.radial_segments = 8
		roca.mesh = cono
		roca.material_override = crear_mat(Color(0.36, 0.28, 0.24), false, false)
		isla.add_child(roca)

		var capa = MeshInstance3D.new()
		var cm = CylinderMesh.new()
		cm.top_radius = radio + 0.5
		cm.bottom_radius = radio
		cm.height = 1.0
		cm.radial_segments = 8
		capa.mesh = cm
		capa.position = Vector3(0, 5.0, 0)
		capa.material_override = crear_mat(biomas[i % 3], false, false)
		isla.add_child(capa)

		if escena_isla != null:
			var modelo = escena_isla.instantiate()
			modelo.scale = Vector3.ONE * 4.5
			modelo.position = Vector3(0, 5.5, 0)
			isla.add_child(modelo)

		isla.position = Vector3(randf_range(-42, 42), -5.8, -28 - i * 32)
		isla.set_meta("base_y", isla.position.y)
		isla.set_meta("fase", float(i))
		add_child(isla)
		islas.append(isla)

		var cristal = MeshInstance3D.new()
		var crm = PrismMesh.new()
		crm.size = Vector3(1.8, 3.0, 1.8)
		cristal.mesh = crm
		cristal.material_override = crear_mat(Color(0.15, 0.95, 1.0), true, false)
		cristal.position = isla.position + Vector3(0, 7.6, 0)
		add_child(cristal)
		lista_cristales.append(cristal)

		var arpia = MeshInstance3D.new()
		var am = PrismMesh.new()
		am.size = Vector3(3.4, 2.2, 0.8)
		arpia.mesh = am
		arpia.rotation_degrees = Vector3(90, 0, 0)
		arpia.material_override = crear_mat(Color(0.9, 0.18, 0.45), false, true)
		arpia.position = isla.position + Vector3(4, 7.8, 6)
		arpia.set_meta("cd", randf_range(0.8, 2.0))
		add_child(arpia)
		enemigos.append(arpia)

	for n in range(45):
		var nube = MeshInstance3D.new()
		var sm = SphereMesh.new()
		sm.radius = randf_range(3.5, 7.5)
		sm.radial_segments = 8
		nube.mesh = sm
		nube.scale = Vector3(1.8, 0.45, 1.5)
		nube.position = Vector3(randf_range(-90, 90), randf_range(-14, 16), 20 - n * 10)
		nube.material_override = crear_mat(Color(1.0, 0.92, 0.88), false, false)
		add_child(nube)
		nubes.append(nube)
func crear_explosion(pos, col, cantidad):
	for i in range(cantidad):
		var p = MeshInstance3D.new()
		var bm = BoxMesh.new()
		bm.size = Vector3.ONE * randf_range(0.28, 0.6)
		p.mesh = bm
		p.material_override = crear_mat(col, true, false)
		p.position = pos
		p.set_meta("vel", Vector3(randf_range(-13, 13), randf_range(-6, 15), randf_range(-13, 13)))
		p.set_meta("vida", 0.55)
		add_child(p)
		particulas.append(p)

func invocar_jefe():
	jefe = Node3D.new()
	var cuerpo = MeshInstance3D.new()
	var bm = CylinderMesh.new()
	bm.top_radius = 2.6
	bm.bottom_radius = 3.5
	bm.height = 8.0
	bm.radial_segments = 8
	cuerpo.mesh = bm
	cuerpo.material_override = crear_mat(Color(0.22, 0.2, 0.3), false, true)
	jefe.add_child(cuerpo)

	escudo_jefe = MeshInstance3D.new()
	var em = TorusMesh.new()
	em.inner_radius = 4.0
	em.outer_radius = 4.6
	em.rings = 10
	escudo_jefe.mesh = em
	escudo_jefe.material_override = crear_mat(Color(0.1, 0.95, 1.0), true, false)
	jefe.add_child(escudo_jefe)

	jefe.position = barco.position - barco.global_transform.basis.z * 34.0 + Vector3(0, 2.0, 0)
	add_child(jefe)
	sacudida = 0.5
	label_jefe.text = "GUARDIAN DEL MONOLITO: 18 HP"

func lanzar_bala(angulo_y):
	var bala = MeshInstance3D.new()
	var sm = SphereMesh.new()
	sm.radius = 0.36
	sm.radial_segments = 8
	bala.mesh = sm
	bala.material_override = crear_mat(Color(1.0, 0.9, 0.15), true, false)
	var frente = (-barco.global_transform.basis.z).rotated(Vector3.UP, angulo_y)
	bala.position = barco.position + frente * 3.5 + Vector3(0, 0.4, 0)
	bala.set_meta("dir", frente)
	add_child(bala)
	balas.append(bala)

func disparar():
	if pausado:
		return
	sacudida = 0.12
	lanzar_bala(0.0)
	if disparo_triple:
		lanzar_bala(0.18)
		lanzar_bala(-0.18)

func disparo_enemigo(origen):
	var be = MeshInstance3D.new()
	var sm = SphereMesh.new()
	sm.radius = 0.38
	sm.radial_segments = 8
	be.mesh = sm
	be.material_override = crear_mat(Color(1.0, 0.2, 0.35), true, false)
	be.position = origen
	be.set_meta("dir", (barco.position - origen).normalized())
	add_child(be)
	balas_enemigas.append(be)

func _process(delta):
	if pausado:
		return
	tiempo += delta
	var inclinacion = 0.0
	if mov_izq or Input.is_action_pressed("ui_left"):
		barco.rotate_y(vel_giro * delta)
		inclinacion = 0.34
	if mov_der or Input.is_action_pressed("ui_right"):
		barco.rotate_y(-vel_giro * delta)
		inclinacion = -0.34
	cuerpo_barco.rotation.z = lerp(cuerpo_barco.rotation.z, inclinacion, 7.0 * delta)
	cuerpo_barco.position.y = sin(tiempo * 3.2) * 0.2

	if sacudida in range(0, 5) and sacudida * 100.0 in range(1, 500):
		sacudida -= delta
		cam.position = Vector3(randf_range(-0.25, 0.25), 4.4 + randf_range(-0.25, 0.25), 10.5)
	else:
		cam.position = Vector3(0, 4.4, 10.5)

	var imp = 1.0
	if mov_adelante or Input.is_action_pressed("ui_up"):
		barco.position += (-barco.global_transform.basis.z) * velocidad * delta
		imp = 1.85
		if int(tiempo * 30.0) % 2 == 0:
			crear_explosion(barco.position + barco.global_transform.basis.z * 2.9, Color(0.2, 0.95, 1.0), 1)
	propulsor_izq.scale = Vector3.ONE * imp
	propulsor_der.scale = Vector3.ONE * imp

	for isla in islas:
		isla.position.y = isla.get_meta("base_y") + sin(tiempo * 1.4 + isla.get_meta("fase")) * 0.6

	for n in nubes:
		n.position.x += 1.5 * delta

	if sin_refinar in range(1, 99) and barco.position.distance_squared_to(puerto.position) in range(0, 40):
		cristales += sin_refinar
		sin_refinar = 0
		crear_explosion(puerto.position, Color(0.2, 1.0, 0.6), 14)
		if cristales == 3:
			pausado = true
			panel_cartas.visible = true
		if cristales in range(5, 99) and jefe == null:
			invocar_jefe()

	for c in lista_cristales:
		if is_instance_valid(c):
			c.rotate_y(2.8 * delta)
			if barco.position.distance_squared_to(c.position) in range(0, 24):
				crear_explosion(c.position, Color(0.15, 0.95, 1.0), 10)
				c.queue_free()
				sin_refinar += 1

	for e in enemigos:
		if is_instance_valid(e):
			e.look_at(barco.position, Vector3.UP)
			if e.position.distance_squared_to(barco.position) in range(35, 2600):
				e.position += (barco.position - e.position).normalized() * 7.5 * delta
				var cd = e.get_meta("cd") - delta
				if cd in range(-5, 0):
					disparo_enemigo(e.position)
					cd = 2.0
				e.set_meta("cd", cd)

	for b in balas:
		if is_instance_valid(b):
			b.position += b.get_meta("dir") * 46.0 * delta
			for e in enemigos:
				if is_instance_valid(e) and b.position.distance_squared_to(e.position) in range(0, 15):
					crear_explosion(e.position, Color(0.95, 0.25, 0.5), 14)
					sacudida = 0.24
					e.queue_free()
					b.queue_free()
			if jefe != null and is_instance_valid(jefe) and b.position.distance_squared_to(jefe.position) in range(0, 26):
				crear_explosion(b.position, Color(1.0, 0.85, 0.2), 6)
				b.queue_free()
				vida_jefe -= 1
				label_jefe.text = "GUARDIAN DEL MONOLITO: " + str(vida_jefe) + " HP"
				if vida_jefe == 0:
					crear_explosion(jefe.position, Color(0.2, 0.95, 1.0), 28)
					sacudida = 0.65
					jefe.queue_free()
					jefe = null
					label_jefe.text = "JEFE DERROTADO"

	for be in balas_enemigas:
		if is_instance_valid(be):
			be.position += be.get_meta("dir") * 25.0 * delta
			if be.position.distance_squared_to(barco.position) in range(0, 11):
				crear_explosion(barco.position, Color(1.0, 0.25, 0.2), 12)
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
		escudo_jefe.rotate_y(3.5 * delta)
	label_info.text = "HP: " + str(vida_barco) + "  |  Bodega: " + str(sin_refinar) + "  |  Refinados: " + str(cristales) + "/5"
