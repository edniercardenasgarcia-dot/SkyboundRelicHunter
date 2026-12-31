extends Node3D

var barco: Node3D
var helice: MeshInstance3D
var velocidad := Vector3.ZERO
var direccion_tactil := Vector2.ZERO
var cristales := 0
var etiqueta_puntos: Label

func _ready():
	configurar_cielo_y_luz()
	crear_barco()
	generar_islas_iniciales()
	crear_interfaz_tactil()

func configurar_cielo_y_luz():
	var env = WorldEnvironment.new()
	var environment = Environment.new()
	var sky = Sky.new()
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.15, 0.55, 0.95)
	sky_mat.sky_horizon_color = Color(0.65, 0.88, 1.0)
	sky.sky_material = sky_mat
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.8
	env.environment = environment
	add_child(env)

	var luz = DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45, 35, 0)
	luz.light_energy = 1.2
	add_child(luz)

func crear_barco():
	barco = Node3D.new()
	add_child(barco)

	var casco = MeshInstance3D.new()
	var caja = BoxMesh.new()
	caja.size = Vector3(2.2, 0.7, 3.8)
	var mat_madera = StandardMaterial3D.new()
	mat_madera.albedo_color = Color(0.55, 0.32, 0.14)
	caja.material = mat_madera
	casco.mesh = caja
	barco.add_child(casco)

	var globo = MeshInstance3D.new()
	var esfera = SphereMesh.new()
	esfera.radius = 1.4
	esfera.height = 2.6
	var mat_vela = StandardMaterial3D.new()
	mat_vela.albedo_color = Color(0.95, 0.25, 0.2)
	esfera.material = mat_vela
	globo.mesh = esfera
	globo.position = Vector3(0, 2.3, 0)
	globo.scale = Vector3(1.0, 0.9, 1.5)
	barco.add_child(globo)

	helice = MeshInstance3D.new()
	var aspa = BoxMesh.new()
	aspa.size = Vector3(1.4, 0.2, 0.1)
	helice.mesh = aspa
	helice.position = Vector3(0, 0.2, 2.0)
	barco.add_child(helice)

	var cam = Camera3D.new()
	cam.position = Vector3(0, 5.5, 9.5)
	cam.rotation_degrees = Vector3(-22, 0, 0)
	barco.add_child(cam)

func generar_islas_iniciales():
	var posiciones = [Vector3(0, -2, -18), Vector3(16, 1, -35), Vector3(-18, -1, -45), Vector3(8, 3, -65)]
	for pos in posiciones:
		var isla = MeshInstance3D.new()
		var cono = CylinderMesh.new()
		cono.top_radius = 5.5
		cono.bottom_radius = 0.5
		cono.height = 4.5
		var mat_pasto = StandardMaterial3D.new()
		mat_pasto.albedo_color = Color(0.22, 0.72, 0.32)
		cono.material = mat_pasto
		isla.mesh = cono
		isla.position = pos
		add_child(isla)

func crear_interfaz_tactil():
	var canvas = CanvasLayer.new()
	add_child(canvas)

	etiqueta_puntos = Label.new()
	etiqueta_puntos.text = "Cristales: 0"
	etiqueta_puntos.position = Vector2(30, 25)
	etiqueta_puntos.add_theme_font_size_override("font_size", 28)
	canvas.add_child(etiqueta_puntos)

func _input(event):
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		if event.pressed or event is InputEventScreenDrag:
			var centro = Vector2(200, 520)
			var delta_pos = (event.position - centro) / 100.0
			direccion_tactil = delta_pos.limit_length(1.0)
		else:
			direccion_tactil = Vector2.ZERO

func _process(delta):
	if helice:
		helice.rotate_z(15.0 * delta)
	if barco:
		var mov = Vector3(direccion_tactil.x, 0, direccion_tactil.y)
		barco.position += mov * 12.0 * delta
		barco.rotation.z = lerp(barco.rotation.z, -direccion_tactil.x * 0.25, 6.0 * delta)
		barco.rotation.x = lerp(barco.rotation.x, direccion_tactil.y * 0.15, 6.0 * delta)
