extends Node3D

var cristales = 0
var sin_refinar = 0
var vida_barco = 100
var velocidad = 13.0
var vel_giro = 2.3
var barco = Node3D.new()
var cuerpo_barco = Node3D.new()
var propulsor_izq = null
var propulsor_der = null
var islas = []
var lista_cristales = []
var enemigos = []
var balas = []
var balas_enemigas = []
var nubes = []
var puerto = null
var jefe = null
var vida_jefe = 12
var escudo_jefe = null
var label_info = Label.new()
var label_jefe = Label.new()
var mov_adelante = false
var mov_izq = false
var mov_der = false
var tiempo = 0.0

func _ready():
	crear_entorno()
	crear_galeon()
	generar_mundo()
	crear_interfaz()

func crear_entorno():
	var env = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky = Sky.new()
	var mat_sky = ProceduralSkyMaterial.new()
	mat_sky.sky_top_color = Color(0.12, 0.42, 0.88)
	mat_sky.sky_horizon_color = Color(0.68, 0.88, 1.0)
	mat_sky.ground_horizon_color = Color(0.68, 0.88, 1.0)
	mat_sky.ground_bottom_color = Color(0.35, 0.65, 0.95)
	sky.sky_material = mat_sky
	e.sky = sky
	e.glow_enabled = true
	e.glow_intensity = 1.0
	env.environment = e
	add_child(env)
	var luz = DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45, 35, 0)
	luz.light_energy = 1.25
	add_child(luz)
	var cam = Camera3D.new()
	cam.position = Vector3(0, 5.2, 11.5)
	cam.rotation_degrees = Vector3(-16, 0, 0)
	barco.add_child(cam)
func crear_mat(col, brillo):
	var m = StandardMaterial3D.new()
	m.albedo_color = col
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	if brillo:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = 1.7
	return m

func crear_galeon():
	barco.add_child(cuerpo_barco)
	var proa = MeshInstance3D.new()
	var pm = PrismMesh.new()
	pm.size = Vector3(2.4, 4.8, 1.2)
	proa.mesh = pm
	proa.rotation_degrees = Vector3(-90, 0, 0)
	proa.material_override = crear_mat(Color(0.55, 0.3, 0.14), false)
	cuerpo_barco.add_child(proa)

	var popa = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(2.1, 0.9, 1.4)
	popa.mesh = box
	popa.position = Vector3(0, 0.4, 1.5)
	popa.material_override = crear_mat(Color(0.68, 0.4, 0.2), false)
	cuerpo_barco.add_child(popa)

	var ala_izq = MeshInstance3D.new()
	var am = PrismMesh.new()
	am.size = Vector3(3.6, 1.4, 0.12)
	ala_izq.mesh = am
	ala_izq.rotation_degrees = Vector3(90, 0, -12)
	ala_izq.position = Vector3(-2.2, 0.25, 0.4)
	ala_izq.material_override = crear_mat(Color(0.95, 0.9, 0.78), false)
	cuerpo_barco.add_child(ala_izq)

	var ala_der = ala_izq.duplicate()
	ala_der.rotation_degrees = Vector3(90, 0, 12)
	ala_der.position = Vector3(2.2, 0.25, 0.4)
	cuerpo_barco.add_child(ala_der)

	var vela = MeshInstance3D.new()
	var vm = PrismMesh.new()
	vm.size = Vector3(2.6, 2.4, 0.12)
	vela.mesh = vm
	vela.position = Vector3(0, 1.9, -0.2)
	vela.material_override = crear_mat(Color(0.92, 0.25, 0.22), false)
	cuerpo_barco.add_child(vela)

	var canon = MeshInstance3D.new()
	var cm = CylinderMesh.new()
	cm.top_radius = 0.14
	cm.bottom_radius = 0.22
	cm.height = 1.5
	canon.mesh = cm
	canon.rotation_degrees = Vector3(90, 0, 0)
	canon.position = Vector3(0, 0.4, -2.4)
	canon.material_override = crear_mat(Color(0.22, 0.25, 0.3), false)
	cuerpo_barco.add_child(canon)

	propulsor_izq = MeshInstance3D.new()
	var pr = SphereMesh.new()
	pr.radius = 0.26
	pr.radial_segments = 6
	propulsor_izq.mesh = pr
	propulsor_izq.position = Vector3(-0.65, 0.35, 2.3)
	propulsor_izq.material_override = crear_mat(Color(0.15, 0.9, 1.0), true)
	cuerpo_barco.add_child(propulsor_izq)

	propulsor_der = propulsor_izq.duplicate()
	propulsor_der.position = Vector3(0.65, 0.35, 2.3)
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

func generar_mundo():
	puerto = MeshInstance3D.new()
	var tm = TorusMesh.new()
	tm.inner_radius = 4.2
	tm.outer_radius = 4.8
	tm.rings = 8
	puerto.mesh = tm
	puerto.rotation_degrees = Vector3(90, 0, 0)
	puerto.position = Vector3(0, 1.5, -10)
	puerto.material_override = crear_mat(Color(0.2, 1.0, 0.55), true)
	add_child(puerto)

	var colores_bioma = [Color(0.22, 0.72, 0.34), Color(0.85, 0.55, 0.22), Color(0.55, 0.35, 0.85)]
	for i in range(10):
		var isla = Node3D.new()
		var roca = MeshInstance3D.new()
		var cono = CylinderMesh.new()
		cono.top_radius = 5.2
		cono.bottom_radius = 0.4
		cono.height = 4.2
		cono.radial_segments = 7
		roca.mesh = cono
		roca.material_override = crear_mat(Color(0.42, 0.34, 0.28), false)
		isla.add_child(roca)

		var capa = MeshInstance3D.new()
		var cm = CylinderMesh.new()
		cm.top_radius = 5.4
		cm.bottom_radius = 5.2
		cm.height = 0.5
		cm.radial_segments = 7
		capa.mesh = cm
		capa.position = Vector3(0, 2.1, 0)
		capa.material_override = crear_mat(colores_bioma[i % 3], false)
		isla.add_child(capa)

		isla.position = Vector3(randf_range(-40, 40), -2.5, -24 - i * 26)
		add_child(isla)
		islas.append(isla)

		var cristal = MeshInstance3D.new()
		var crm = PrismMesh.new()
		crm.size = Vector3(1.1, 1.9, 1.1)
		cristal.mesh = crm
		cristal.material_override = crear_mat(Color(0.15, 0.92, 1.0), true)
		cristal.position = isla.position + Vector3(0, 3.7, 0)
		add_child(cristal)
		lista_cristales.append(cristal)

		var arpia = MeshInstance3D.new()
		var am = PrismMesh.new()
		am.size = Vector3(2.4, 1.5, 0.6)
		arpia.mesh = am
		arpia.rotation_degrees = Vector3(90, 0, 0)
		arpia.material_override = crear_mat(Color(0.85, 0.18, 0.45), false)
		arpia.position = isla.position + Vector3(4, 3.8, 0)
		arpia.set_meta("cd", randf_range(1.0, 2.5))
		add_child(arpia)
		enemigos.append(arpia)

	for n in range(18):
		var nube = MeshInstance3D.new()
		var bm = BoxMesh.new()
		bm.size = Vector3(randf_range(5, 11), 1.4, randf_range(4, 9))
		nube.mesh = bm
		nube.position = Vector3(randf_range(-65, 65), randf_range(5, 14), -n * 16)
		nube.material_override = crear_mat(Color(0.95, 0.97, 1.0), false)
		add_child(nube)
		nubes.append(nube)
func invocar_jefe():
	jefe = Node3D.new()
	var cuerpo = MeshInstance3D.new()
	var bm = CylinderMesh.new()
	bm.top_radius = 1.9
	bm.bottom_radius = 2.6
	bm.height = 6.0
	bm.radial_segments = 6
	cuerpo.mesh = bm
	cuerpo.material_override = crear_mat(Color(0.22, 0.22, 0.3), false)
	jefe.add_child(cuerpo)

	escudo_jefe = MeshInstance3D.new()
	var em = TorusMesh.new()
	em.inner_radius = 3.0
	em.outer_radius = 3.5
	em.rings = 8
	escudo_jefe.mesh = em
	escudo_jefe.material_override = crear_mat(Color(0.1, 0.9, 1.0), true)
	jefe.add_child(escudo_jefe)

	jefe.position = barco.position - barco.global_transform.basis.z * 30.0 + Vector3(0, 1.5, 0)
	add_child(jefe)
	label_jefe.text = "GUARDIAN DEL MONOLITO: 12 HP"

func disparar():
	var bala = MeshInstance3D.new()
	var sm = SphereMesh.new()
	sm.radius = 0.28
	sm.radial_segments = 6
	bala.mesh = sm
	bala.material_override = crear_mat(Color(1.0, 0.88, 0.15), true)
	var frente = -barco.global_transform.basis.z
	bala.position = barco.position + frente * 2.8 + Vector3(0, 0.4, 0)
	bala.set_meta("dir", frente)
	add_child(bala)
	balas.append(bala)

func disparo_enemigo(origen):
	var be = MeshInstance3D.new()
	var sm = SphereMesh.new()
	sm.radius = 0.32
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
		inclinacion = 0.28
	if mov_der or Input.is_action_pressed("ui_right"):
		barco.rotate_y(-vel_giro * delta)
		inclinacion = -0.28
	cuerpo_barco.rotation.z = lerp(cuerpo_barco.rotation.z, inclinacion, 6.0 * delta)
	cuerpo_barco.position.y = sin(tiempo * 3.0) * 0.15

	var imp = 1.0
	if mov_adelante or Input.is_action_pressed("ui_up"):
		barco.position += (-barco.global_transform.basis.z) * velocidad * delta
		imp = 1.65
	propulsor_izq.scale = Vector3.ONE * imp
	propulsor_der.scale = Vector3.ONE * imp

	if sin_refinar in range(1, 99) and barco.position.distance_squared_to(puerto.position) in range(0, 30):
		cristales += sin_refinar
		sin_refinar = 0
		if cristales in range(5, 99) and jefe == null:
			invocar_jefe()

	for n in nubes:
		n.position.x += 1.2 * delta

	for c in lista_cristales:
		if is_instance_valid(c):
			c.rotate_y(2.5 * delta)
			if barco.position.distance_squared_to(c.position) in range(0, 15):
				c.queue_free()
				sin_refinar += 1

	for e in enemigos:
		if is_instance_valid(e):
			e.look_at(barco.position, Vector3.UP)
			if e.position.distance_squared_to(barco.position) in range(30, 1400):
				e.position += (barco.position - e.position).normalized() * 5.5 * delta
				var cd = e.get_meta("cd") - delta
				if cd in range(-5, 0):
					disparo_enemigo(e.position)
					cd = 2.4
				e.set_meta("cd", cd)

	for b in balas:
		if is_instance_valid(b):
			b.position += b.get_meta("dir") * 40.0 * delta
			for e in enemigos:
				if is_instance_valid(e) and b.position.distance_squared_to(e.position) in range(0, 11):
					e.queue_free()
					b.queue_free()
			if jefe != null and is_instance_valid(jefe) and b.position.distance_squared_to(jefe.position) in range(0, 20):
				b.queue_free()
				vida_jefe -= 1
				label_jefe.text = "GUARDIAN DEL MONOLITO: " + str(vida_jefe) + " HP"
				if vida_jefe == 0:
					jefe.queue_free()
					jefe = null
					label_jefe.text = "JEFE DERROTADO"

	for be in balas_enemigas:
		if is_instance_valid(be):
			be.position += be.get_meta("dir") * 22.0 * delta
			if be.position.distance_squared_to(barco.position) in range(0, 8):
				be.queue_free()
				vida_barco -= 15
				if vida_barco in range(-100, 1):
					vida_barco = 100
					sin_refinar = 0
					barco.position = Vector3.ZERO
					barco.rotation = Vector3.ZERO

	if jefe != null and is_instance_valid(jefe):
		escudo_jefe.rotate_y(3.0 * delta)
	label_info.text = "HP: " + str(vida_barco) + "  |  Bodega: " + str(sin_refinar) + "  |  Refinados: " + str(cristales) + "/5"
