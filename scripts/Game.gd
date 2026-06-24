extends Node3D
## College Simulator — builds the campus, the player, the HUD and the exam system.

const Player := preload("res://scripts/Player.gd")

# ---------------------------------------------------------------------------
#  SUBJECTS  (name -> colour + spawn position of its exam station)
# ---------------------------------------------------------------------------
var subjects := [
	{"name": "Mathematics",      "color": Color(0.20, 0.55, 0.95), "pos": Vector3(-14, 0, -14)},
	{"name": "Physics",          "color": Color(0.85, 0.30, 0.30), "pos": Vector3(  0, 0, -18)},
	{"name": "Chemistry",        "color": Color(0.30, 0.80, 0.45), "pos": Vector3( 14, 0, -14)},
	{"name": "Biology",          "color": Color(0.55, 0.80, 0.25), "pos": Vector3( 18, 0,   0)},
	{"name": "Computer Science", "color": Color(0.55, 0.45, 0.90), "pos": Vector3( 14, 0,  14)},
	{"name": "History",          "color": Color(0.80, 0.60, 0.25), "pos": Vector3(  0, 0,  18)},
	{"name": "Literature",       "color": Color(0.90, 0.45, 0.70), "pos": Vector3(-14, 0,  14)},
	{"name": "Economics",        "color": Color(0.25, 0.75, 0.80), "pos": Vector3(-18, 0,   0)},
]

# ---------------------------------------------------------------------------
#  QUESTION BANK  ({q, opts, correct(index into opts), exp})
# ---------------------------------------------------------------------------
var question_bank := {
	"Mathematics": [
		{"q": "Evaluate the Gaussian integral  ∫₀^∞ e^(−x²) dx.",
		 "opts": ["√π / 2", "π / 2", "√π", "1"], "correct": 0,
		 "exp": "∫₋∞^∞ e^(−x²)dx = √π, so the half-line integral is √π/2."},
		{"q": "How many DISTINCT real roots does  x³ − 3x + 1 = 0  have?",
		 "opts": ["3", "1", "2", "0"], "correct": 0,
		 "exp": "Its discriminant is positive (−4(−3)³−27 = 81 > 0), giving three real roots."},
		{"q": "What is  d/dx [ arctan(x) ] ?",
		 "opts": ["1 / (1 + x²)", "1 / √(1 − x²)", "−1 / (1 + x²)", "x / (1 + x²)"], "correct": 0,
		 "exp": "The derivative of arctan(x) is 1/(1+x²)."},
		{"q": "The sum of the series  Σ (n=1→∞) 1/n²  equals:",
		 "opts": ["π² / 6", "π / 4", "e", "2"], "correct": 0,
		 "exp": "The Basel problem: Σ1/n² = π²/6 ≈ 1.6449."},
		{"q": "What is the rank of a 3×3 matrix whose every entry equals 1?",
		 "opts": ["1", "3", "2", "0"], "correct": 0,
		 "exp": "All rows are identical, so the row space is one-dimensional → rank 1."},
	],
	"Physics": [
		{"q": "What are the dimensions of Planck's constant h?",
		 "opts": ["M L² T⁻¹", "M L T⁻¹", "M L² T⁻²", "M L⁻¹ T"], "correct": 0,
		 "exp": "h = E/ν has units J·s = (M L² T⁻²)(T) = M L² T⁻¹ (angular momentum)."},
		{"q": "A photon's momentum p relates to its wavelength λ by:",
		 "opts": ["p = h / λ", "p = h λ", "p = h / (2λ)", "p = λ / h"], "correct": 0,
		 "exp": "de Broglie / photon momentum: p = h/λ."},
		{"q": "Earth's escape velocity is approximately:",
		 "opts": ["11.2 km/s", "7.9 km/s", "9.8 km/s", "30 km/s"], "correct": 0,
		 "exp": "v = √(2GM/R) ≈ 11.2 km/s (7.9 km/s is low-orbit speed)."},
		{"q": "The Pauli exclusion principle applies to:",
		 "opts": ["Fermions", "Bosons", "Photons", "Phonons"], "correct": 0,
		 "exp": "Half-integer-spin particles (fermions) cannot share a quantum state."},
		{"q": "In a purely capacitive AC circuit, current leads voltage by:",
		 "opts": ["90°", "0°", "180°", "45°"], "correct": 0,
		 "exp": "For a capacitor, current leads the voltage by a quarter cycle (90°)."},
	],
	"Chemistry": [
		{"q": "What is the hybridisation of carbon in CO₂?",
		 "opts": ["sp", "sp²", "sp³", "sp³d"], "correct": 0,
		 "exp": "Two sigma bonds + two pi bonds, linear geometry → sp."},
		{"q": "What is the pH of a 0.001 M HCl solution?",
		 "opts": ["3", "2", "11", "1"], "correct": 0,
		 "exp": "[H⁺] = 10⁻³ M → pH = −log(10⁻³) = 3."},
		{"q": "Which element has the highest FIRST ionisation energy?",
		 "opts": ["He", "H", "Li", "Ne"], "correct": 0,
		 "exp": "Helium has the highest first ionisation energy of all elements (2372 kJ/mol)."},
		{"q": "What is the oxidation state of Mn in KMnO₄?",
		 "opts": ["+7", "+4", "+2", "+6"], "correct": 0,
		 "exp": "K(+1) + Mn + 4·O(−2) = 0 → Mn = +7."},
		{"q": "Which quantum number determines the shape of an orbital?",
		 "opts": ["Azimuthal (l)", "Principal (n)", "Magnetic (mₗ)", "Spin (mₛ)"], "correct": 0,
		 "exp": "The azimuthal/angular-momentum quantum number l defines orbital shape (s, p, d…)."},
	],
	"Biology": [
		{"q": "Which enzyme unwinds the DNA double helix during replication?",
		 "opts": ["Helicase", "Ligase", "Polymerase", "Primase"], "correct": 0,
		 "exp": "Helicase breaks hydrogen bonds to separate the two strands."},
		{"q": "In which phase of meiosis do HOMOLOGOUS chromosomes separate?",
		 "opts": ["Anaphase I", "Anaphase II", "Metaphase I", "Prophase II"], "correct": 0,
		 "exp": "Homologues separate in Anaphase I; sister chromatids separate in Anaphase II."},
		{"q": "Which molecule delivers amino acids to the ribosome?",
		 "opts": ["tRNA", "mRNA", "rRNA", "DNA"], "correct": 0,
		 "exp": "Transfer RNA carries specific amino acids matched to mRNA codons."},
		{"q": "The Calvin cycle of photosynthesis takes place in the:",
		 "opts": ["Stroma", "Thylakoid lumen", "Grana", "Mitochondrial matrix"], "correct": 0,
		 "exp": "Light-independent reactions occur in the stroma of the chloroplast."},
		{"q": "A resting neuron's membrane potential is maintained mainly by:",
		 "opts": ["Na⁺/K⁺ ATPase pump", "Glucose transport", "Calcium channels", "Myelin"], "correct": 0,
		 "exp": "The sodium–potassium pump establishes the ionic gradients (~ −70 mV)."},
	],
	"Computer Science": [
		{"q": "What is the AVERAGE-case time complexity of quicksort?",
		 "opts": ["O(n log n)", "O(n²)", "O(n)", "O(log n)"], "correct": 0,
		 "exp": "Average O(n log n); worst case O(n²) on already-sorted input with bad pivots."},
		{"q": "A problem that is in NP and also NP-hard is called:",
		 "opts": ["NP-complete", "P", "co-NP", "Undecidable"], "correct": 0,
		 "exp": "NP-complete = in NP AND every NP problem reduces to it (NP-hard)."},
		{"q": "Which data structure underlies a breadth-first search (BFS)?",
		 "opts": ["Queue", "Stack", "Heap", "Hash set"], "correct": 0,
		 "exp": "BFS uses a FIFO queue; DFS uses a stack."},
		{"q": "The time complexity of binary search on a sorted array is:",
		 "opts": ["O(log n)", "O(n)", "O(n log n)", "O(1)"], "correct": 0,
		 "exp": "Each step halves the search space → logarithmic."},
		{"q": "In CAP theorem, a network partition forces a trade-off between:",
		 "opts": ["Consistency & Availability", "Cost & Performance", "CPU & Memory", "Latency & Bandwidth"], "correct": 0,
		 "exp": "Under a partition you may keep only Consistency OR Availability, not both."},
	],
	"History": [
		{"q": "The Peace of Westphalia (1648) ended which conflict?",
		 "opts": ["The Thirty Years' War", "The Hundred Years' War", "The War of the Roses", "The Napoleonic Wars"], "correct": 0,
		 "exp": "It ended the Thirty Years' War and shaped the modern nation-state system."},
		{"q": "Who became the first emperor of a unified China (221 BC)?",
		 "opts": ["Qin Shi Huang", "Han Wudi", "Sun Yat-sen", "Kublai Khan"], "correct": 0,
		 "exp": "Qin Shi Huang unified the warring states and standardised script & measures."},
		{"q": "In which year was the Magna Carta sealed?",
		 "opts": ["1215", "1066", "1492", "1789"], "correct": 0,
		 "exp": "King John sealed Magna Carta at Runnymede in 1215."},
		{"q": "The Bolshevik (October) Revolution occurred in which year?",
		 "opts": ["1917", "1905", "1914", "1922"], "correct": 0,
		 "exp": "The Bolsheviks seized power in October/November 1917 (Julian/Gregorian)."},
	],
	"Literature": [
		{"q": "Who wrote 'One Hundred Years of Solitude'?",
		 "opts": ["Gabriel García Márquez", "Jorge Luis Borges", "Pablo Neruda", "Mario Vargas Llosa"], "correct": 0,
		 "exp": "García Márquez's 1967 masterpiece of magical realism."},
		{"q": "'To be, or not to be' is a soliloquy from which play?",
		 "opts": ["Hamlet", "Macbeth", "Othello", "King Lear"], "correct": 0,
		 "exp": "Spoken by the Prince of Denmark in Shakespeare's Hamlet, Act 3."},
		{"q": "The epic poem 'The Divine Comedy' was written by:",
		 "opts": ["Dante Alighieri", "Homer", "Virgil", "Petrarch"], "correct": 0,
		 "exp": "Dante's 14th-century allegory of Inferno, Purgatorio and Paradiso."},
		{"q": "Which narrative technique is most associated with James Joyce's 'Ulysses'?",
		 "opts": ["Stream of consciousness", "Iambic pentameter", "Epistolary form", "Frame narrative"], "correct": 0,
		 "exp": "Joyce is famed for interior monologue / stream of consciousness."},
	],
	"Economics": [
		{"q": "Under the income approach, GDP EXCLUDES:",
		 "opts": ["Transfer payments", "Wages", "Rent", "Corporate profits"], "correct": 0,
		 "exp": "Transfers (e.g. pensions) aren't payment for current production, so excluded."},
		{"q": "Consumer equilibrium for two goods requires:",
		 "opts": ["MUx/Px = MUy/Py", "Px = Py", "MUx = MUy", "MUx/MUy = 1"], "correct": 0,
		 "exp": "Utility is maximised when marginal utility per dollar is equal across goods."},
		{"q": "A monopoly maximises profit where:",
		 "opts": ["MR = MC", "P = MC", "P = AC", "MR = 0"], "correct": 0,
		 "exp": "Like all firms it sets marginal revenue = marginal cost, then prices off demand."},
		{"q": "If demand is price-INELASTIC, a price rise causes total revenue to:",
		 "opts": ["Increase", "Decrease", "Stay constant", "Fall to zero"], "correct": 0,
		 "exp": "Inelastic (|E|<1): quantity falls less than price rises, so revenue increases."},
	],
}

# ---------------------------------------------------------------------------
#  STATE
# ---------------------------------------------------------------------------
var player: CharacterBody3D
var stations := []          # {name, color, pos, node}
var answered := {}          # "Subject#idx" -> true
var correct_count := 0
var answered_count := 0
const GRADUATE_AT := 12     # correct answers needed for the diploma

var near_station := -1      # index of station the player is near, or -1
var quiz_open := false
var graduated := false
var anim_t := 0.0           # animation clock for bobbing icons

# current question
var cur_subject := ""
var cur_qidx := -1
var cur_order := []         # shuffled option order
var cur_answered := false

# UI nodes
var ui: CanvasLayer
var prompt_label: Label
var hud_label: RichTextLabel
var intro_panel: Panel
var quiz_panel: Panel
var quiz_title: Label
var quiz_question: Label
var quiz_buttons := []
var quiz_feedback: RichTextLabel
var quiz_continue: Button
var grad_panel: Panel
var grad_label: RichTextLabel

func _ready() -> void:
	randomize()
	_build_environment()
	_build_stations()
	_build_player()
	_build_ui()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE  # intro screen shown first
	player.can_move = false

# ===========================================================================
#  WORLD
# ===========================================================================
func _make_material(c: Color, emissive := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	if emissive > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emissive
	return m

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, c: Color, collide := true, emissive := 0.0) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = _make_material(c, emissive)
	mesh.position = pos
	parent.add_child(mesh)
	if collide:
		var body := StaticBody3D.new()
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		col.shape = shape
		body.add_child(col)
		body.position = pos
		parent.add_child(body)
	return mesh

# ---- school dimensions ---------------------------------------------------
const WALL_H := 6.0
const WALL_T := 0.4
const CORR_HALF := 3.0             # central corridor half-width (x: -3..3)
const ROOMS_PER_SIDE := 4
const ROOM_DEPTH := 13.5           # 4 × 13.5 = 54 = full length → rooms tile flush, no gaps
const DOOR_W := 3.2
const DOOR_H := 3.4
const WOOD := Color(0.40, 0.26, 0.15)
const WOOD_DARK := Color(0.30, 0.19, 0.10)
const WALL_C := Color(0.93, 0.94, 0.96)        # clean white classroom / corridor walls
const ROOM_LIGHT := Color(1.0, 1.0, 1.0)       # uniform white room lighting
const TEACHER_CLOTH := Color(0.32, 0.34, 0.40) # identical faculty attire in every room
const FOOT_X := 16.0               # building half-width  (x: -16..16)
const FOOT_Z := 27.0               # building half-length (z: -27..27)
# subject -> short caption shown next to the doodle on the corridor wall
const DOODLE_CAPTION := {
	"Mathematics":      "÷  log\n√   π",
	"History":          "1492",
	"Economics":        "$",
}

func _build_environment() -> void:
	# Sky + ambient light
	var env := Environment.new()
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.35, 0.55, 0.85)
	sky_mat.sky_horizon_color = Color(0.78, 0.85, 0.95)
	sky_mat.ground_bottom_color = Color(0.30, 0.32, 0.36)
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_512
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.0

	# --- Cinematic tonemapping & exposure ---
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0

	# --- Screen-space ambient occlusion ---
	env.ssao_enabled = true
	env.ssao_radius = 2.0
	env.ssao_intensity = 3.0
	env.ssao_detail = 1.0

	# --- Screen-space indirect lighting (bounce light) ---
	env.ssil_enabled = true
	env.ssil_radius = 6.0
	env.ssil_intensity = 1.5

	# --- Screen-space reflections ---
	env.ssr_enabled = true
	env.ssr_max_steps = 128
	env.ssr_fade_in = 0.15
	env.ssr_fade_out = 2.0

	# --- Real-time global illumination (SDFGI) ---
	env.sdfgi_enabled = true
	env.sdfgi_use_occlusion = true
	env.sdfgi_bounce_feedback = 0.75
	env.sdfgi_cascades = 6
	env.sdfgi_min_cell_size = 0.05

	# --- Bloom / glow ---
	env.glow_enabled = true
	env.glow_intensity = 1.0
	env.glow_strength = 1.1
	env.glow_bloom = 0.25
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.glow_hdr_threshold = 0.9

	# --- Volumetric fog (atmosphere / light shafts) ---
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.015
	env.volumetric_fog_albedo = Color(0.90, 0.92, 1.0)
	env.volumetric_fog_gi_inject = 1.0
	env.volumetric_fog_length = 96.0

	# --- Subtle color grading ---
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.02
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.10

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -45, 0)
	sun.light_energy = 1.1
	sun.light_color = Color(1.0, 0.97, 0.92)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 120.0
	sun.shadow_blur = 1.0
	add_child(sun)

	# Solid floor collision under the whole building
	_add_box(self, Vector3(2 * FOOT_X + 2, 1.0, 2 * FOOT_Z + 2), Vector3(0, -0.5, 0), Color(0.5, 0.5, 0.5))
	# Light-brown wooden plank floor laid on top
	_build_wooden_floor()

	# Ceiling over the whole school
	_add_box(self, Vector3(2 * FOOT_X + 1, WALL_T, 2 * FOOT_Z + 1), Vector3(0, WALL_H + 0.1, 0), Color(0.90, 0.90, 0.93), false)

	# Outer perimeter — clean white walls
	_add_box(self, Vector3(2 * FOOT_X, WALL_H, WALL_T), Vector3(0, WALL_H / 2, -FOOT_Z), WALL_C)
	_add_box(self, Vector3(2 * FOOT_X, WALL_H, WALL_T), Vector3(0, WALL_H / 2,  FOOT_Z), WALL_C)
	_add_box(self, Vector3(WALL_T, WALL_H, 2 * FOOT_Z), Vector3(-FOOT_X, WALL_H / 2, 0), WALL_C)
	_add_box(self, Vector3(WALL_T, WALL_H, 2 * FOOT_Z), Vector3( FOOT_X, WALL_H / 2, 0), WALL_C)

	# Corridor lighting (white)
	for cz in [-20, -10, 0, 10, 20]:
		_add_ceiling_light(Vector3(0, WALL_H - 0.6, cz), ROOM_LIGHT, 2.2, 16.0)

func _build_wooden_floor() -> void:
	# dark substrate so the gaps between boards read as plank seams
	_add_box(self, Vector3(2 * FOOT_X + 1, 0.08, 2 * FOOT_Z + 1), Vector3(0, 0.02, 0), Color(0.20, 0.12, 0.06), false)
	# light-brown planks with per-board shade variation + staggered cross seams
	var palette := [
		Color(0.66, 0.47, 0.29), Color(0.60, 0.42, 0.25),
		Color(0.72, 0.53, 0.34), Color(0.56, 0.39, 0.23),
		Color(0.69, 0.50, 0.31),
	]
	var pw := 0.72          # plank width (x)
	var board_len := 8.5    # board length (z) before a cross seam
	var seam := 0.05
	var nx := int((2 * FOOT_X) / pw)
	var x0 := -(nx * pw) / 2.0
	for ix in range(nx):
		var px := x0 + pw * (ix + 0.5)
		var stagger := board_len * 0.5 if (ix % 2 == 1) else 0.0
		var z := -FOOT_Z - stagger
		var bi := ix
		while z < FOOT_Z:
			var zl: float = max(z, -FOOT_Z)
			var zr: float = min(z + board_len, FOOT_Z)
			var seg := zr - zl
			if seg > 0.15:
				var col: Color = palette[bi % palette.size()]
				var m := _add_box(self, Vector3(pw - seam, 0.08, seg - seam), Vector3(px, 0.07, (zl + zr) / 2.0), col, false)
				var mat := m.material_override as StandardMaterial3D
				mat.roughness = 0.55
				mat.metallic = 0.0
			z += board_len
			bi += 1

func _add_ceiling_light(pos: Vector3, c: Color, energy: float, rng: float) -> void:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = c
	l.light_energy = energy
	l.omni_range = rng
	add_child(l)
	# little fixture
	_add_box(self, Vector3(1.0, 0.1, 1.0), pos + Vector3(0, 0.35, 0), Color(1, 1, 0.85), false, 0.6)

func _build_stations() -> void:
	# Two symmetric wings off a central corridor; 4 identical rooms on each side.
	_build_wing(subjects.slice(0, 4), -1.0)   # left  wing  (rooms x: -16 .. -3)
	_build_wing(subjects.slice(4, 8),  1.0)   # right wing  (rooms x:   3 .. 16)

func _build_wing(subj_list: Array, dir: float) -> void:
	# dir = -1 → wing on the -x side, +1 → +x side.  Fully mirror-symmetric.
	var inner_x := dir * CORR_HALF                  # corridor wall (carries the doorways)
	var cx := dir * (CORR_HALF + FOOT_X) / 2.0       # x centre of every room in this wing
	var room_w := FOOT_X - CORR_HALF                 # room width along x
	var inward := dir                                # +dir points deeper into the room
	var face_pos_x := dir < 0.0                      # corridor-side signs face the corridor

	# --- one continuous corridor wall with a clean doorway per room ---
	var z := -FOOT_Z
	for i in range(ROOMS_PER_SIDE):
		var zc := -FOOT_Z + ROOM_DEPTH * (i + 0.5)
		var lo := zc - DOOR_W / 2.0
		var seg := lo - z
		if seg > 0.05:
			_add_box(self, Vector3(WALL_T, WALL_H, seg), Vector3(inner_x, WALL_H / 2, z + seg / 2.0), WALL_C)
		# lintel above the open doorway
		_add_box(self, Vector3(WALL_T, WALL_H - DOOR_H, DOOR_W), Vector3(inner_x, (DOOR_H + WALL_H) / 2.0, zc), WALL_C)
		# framed jambs
		_add_box(self, Vector3(WALL_T + 0.12, DOOR_H, 0.18), Vector3(inner_x, DOOR_H / 2.0, zc - DOOR_W / 2.0), WOOD_DARK)
		_add_box(self, Vector3(WALL_T + 0.12, DOOR_H, 0.18), Vector3(inner_x, DOOR_H / 2.0, zc + DOOR_W / 2.0), WOOD_DARK)
		_build_sign(inner_x, zc, subj_list[i].name, face_pos_x)
		z = zc + DOOR_W / 2.0
	var last := FOOT_Z - z
	if last > 0.05:
		_add_box(self, Vector3(WALL_T, WALL_H, last), Vector3(inner_x, WALL_H / 2, z + last / 2.0), WALL_C)

	# --- shared dividing walls so the 4 rooms sit flush (no in-between pockets) ---
	for j in range(1, ROOMS_PER_SIDE):
		var zdiv := -FOOT_Z + ROOM_DEPTH * j
		_add_box(self, Vector3(room_w, WALL_H, WALL_T), Vector3(cx, WALL_H / 2, zdiv), WALL_C)

	# --- identical fit-out in every room ---
	for i in range(ROOMS_PER_SIDE):
		var s = subj_list[i]
		var zc := -FOOT_Z + ROOM_DEPTH * (i + 0.5)
		_build_chalkboard(cx, zc, inward, s.name)
		_build_classroom(s.name, s.color, cx, zc, inward, face_pos_x)
		_add_ceiling_light(Vector3(cx, WALL_H - 0.6, zc), ROOM_LIGHT, 3.2, 16.0)

func _build_classroom(sname: String, c: Color, cx: float, zc: float, inward: float, face_pos_x: bool) -> void:
	# inward = +x direction pointing DEEPER into the room (away from corridor)
	var desk_x := cx + inward * 0.2
	var teacher_x := cx + inward * 1.45
	var seat_x := cx - inward * 1.6
	var face_student := atan2(-inward, 0.0)   # yaw so local +z points at the student

	# ---- teacher's desk ----
	var desk := Node3D.new()
	desk.position = Vector3(desk_x, 0, zc)
	add_child(desk)
	_add_box(desk, Vector3(1.2, 0.08, 2.2), Vector3(0, 0.92, 0), WOOD_DARK, false)            # top
	_add_box(desk, Vector3(0.08, 0.78, 2.0), Vector3(-inward * 0.52, 0.5, 0), WOOD_DARK, false)  # student-side panel
	for sx in [-0.5, 0.5]:
		for sz in [-1.0, 1.0]:
			_add_box(desk, Vector3(0.1, 0.9, 0.1), Vector3(sx, 0.46, sz), WOOD_DARK, false)   # legs
	# a couple of books + an apple on the desk (cute clutter, neutral tones)
	_add_box(desk, Vector3(0.3, 0.08, 0.45), Vector3(inward * 0.2, 1.0, 0.6), Color(0.50, 0.45, 0.40), false)
	_add_box(desk, Vector3(0.28, 0.07, 0.42), Vector3(inward * 0.2, 1.08, 0.62), Color(0.78, 0.76, 0.72), false)
	var apple := MeshInstance3D.new()
	var am := SphereMesh.new(); am.radius = 0.08; am.height = 0.16
	apple.mesh = am; apple.material_override = _make_material(Color(0.85, 0.2, 0.2))
	apple.position = Vector3(inward * 0.25, 1.0, -0.5)
	desk.add_child(apple)
	# desk nameplate facing the student
	var plate := Label3D.new()
	plate.text = "Prof. of\n" + sname
	plate.font_size = 26
	plate.position = Vector3(-inward * 0.45, 1.04, 0)
	plate.modulate = Color(0.97, 0.93, 0.8)
	plate.outline_size = 6
	plate.outline_modulate = Color.BLACK
	plate.rotation.y = face_student
	desk.add_child(plate)

	# ---- chairs ----
	_build_chair(Vector3(teacher_x, 0, zc), -inward)   # teacher's chair
	_build_chair(Vector3(seat_x, 0, zc), inward)       # YOUR chair (you sit here)

	# ---- the teacher NPC ----
	var teacher := Node3D.new()
	teacher.position = Vector3(teacher_x, 0, zc)
	teacher.rotation.y = face_student
	add_child(teacher)
	_build_teacher(teacher, TEACHER_CLOTH)

	# floating subject sign + bobbing "speak" icon above the teacher (neutral)
	var sign := Label3D.new()
	sign.text = sname
	sign.font_size = 76
	sign.position = Vector3(teacher_x, 2.75, zc)
	sign.modulate = Color(0.16, 0.17, 0.21)
	sign.outline_size = 22
	sign.outline_modulate = Color(0.96, 0.96, 0.96)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(sign)
	var icon := Label3D.new()
	icon.text = "💬"
	icon.font_size = 110
	icon.position = Vector3(teacher_x, 2.3, zc)
	icon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(icon)

	var seat_yaw := (PI / 2.0) if (inward < 0.0) else (-PI / 2.0)
	stations.append({
		"name": sname, "color": c,
		"pos": Vector3(teacher_x, 0, zc),     # proximity target = the teacher
		"seat": Vector3(seat_x, 1.2, zc),     # where the student sits down
		"seat_yaw": seat_yaw,
		"marker": icon, "marker_y": 2.3,
	})

func _build_chair(pos: Vector3, look_dir: float) -> void:
	# look_dir = +x direction the sitter faces; backrest goes behind them
	var ch := Node3D.new()
	ch.position = pos
	add_child(ch)
	var wc := Color(0.32, 0.21, 0.12)
	_add_box(ch, Vector3(0.5, 0.08, 0.5), Vector3(0, 0.5, 0), wc, false)                       # seat
	_add_box(ch, Vector3(0.08, 0.55, 0.5), Vector3(-look_dir * 0.22, 0.78, 0), wc, false)      # backrest
	for lx in [-0.2, 0.2]:
		for lz in [-0.2, 0.2]:
			_add_box(ch, Vector3(0.06, 0.5, 0.06), Vector3(lx, 0.25, lz), wc, false)           # legs

func _build_teacher(t: Node3D, cloth: Color) -> void:
	# seated humanoid built facing local +z (toward the student / desk)
	var skin := Color(0.85, 0.68, 0.55)
	var hair := Color(0.22, 0.14, 0.08)
	var legc := cloth.darkened(0.4)
	_add_box(t, Vector3(0.5, 0.28, 0.45), Vector3(0, 0.62, 0), legc, false)        # pelvis
	_add_box(t, Vector3(0.52, 0.72, 0.32), Vector3(0, 1.05, 0.05), cloth, false)   # torso
	_add_box(t, Vector3(0.14, 0.12, 0.14), Vector3(0, 1.46, 0.05), skin, false)    # neck
	# head
	var head := MeshInstance3D.new()
	var hm := SphereMesh.new(); hm.radius = 0.16; hm.height = 0.34
	head.mesh = hm; head.material_override = _make_material(skin)
	head.position = Vector3(0, 1.62, 0.06)
	t.add_child(head)
	# hair
	var hairm := MeshInstance3D.new()
	var hsm := SphereMesh.new(); hsm.radius = 0.18; hsm.height = 0.30
	hairm.mesh = hsm; hairm.material_override = _make_material(hair)
	hairm.position = Vector3(0, 1.68, -0.03)
	t.add_child(hairm)
	# glasses
	_add_box(t, Vector3(0.2, 0.04, 0.02), Vector3(0, 1.63, 0.22), Color(0.1, 0.1, 0.1), false)
	# arms (upper + forearm resting on desk + hand)
	for ax in [-0.34, 0.34]:
		_add_box(t, Vector3(0.13, 0.42, 0.13), Vector3(ax, 1.05, 0.06), cloth, false)
		_add_box(t, Vector3(0.12, 0.12, 0.46), Vector3(ax * 0.85, 0.86, 0.34), cloth, false)
		_add_box(t, Vector3(0.12, 0.1, 0.12), Vector3(ax * 0.85, 0.84, 0.58), skin, false)
	# legs (thigh forward + shin down + shoe)
	for ax in [-0.16, 0.16]:
		_add_box(t, Vector3(0.18, 0.16, 0.5), Vector3(ax, 0.5, 0.28), legc, false)
		_add_box(t, Vector3(0.15, 0.5, 0.15), Vector3(ax, 0.25, 0.5), legc, false)
		_add_box(t, Vector3(0.18, 0.1, 0.28), Vector3(ax, 0.05, 0.6), Color(0.13, 0.09, 0.07), false)

func _build_chalkboard(cx: float, zc: float, inward: float, sname: String) -> void:
	# mounted flat on the outer wall (perpendicular to x) behind the teacher
	var bx := cx + inward * 6.0
	var face_student := atan2(-inward, 0.0)   # yaw so text faces the room
	_add_box(self, Vector3(0.12, 1.95, 4.7), Vector3(bx + inward * 0.04, 2.6, zc), WOOD_DARK, false)   # frame
	_add_box(self, Vector3(0.08, 1.75, 4.45), Vector3(bx, 2.6, zc), Color(0.12, 0.16, 0.12), false)    # slate
	# chalk ledge
	_add_box(self, Vector3(0.18, 0.06, 4.45), Vector3(bx - inward * 0.06, 1.72, zc), WOOD_DARK, false)
	var txt := Label3D.new()
	txt.text = sname
	txt.font_size = 64
	txt.position = Vector3(bx - inward * 0.07, 2.85, zc)
	txt.modulate = Color(0.95, 0.95, 0.9)
	txt.rotation.y = face_student
	add_child(txt)
	var sub := Label3D.new()
	sub.text = "~ Oral Examination ~"
	sub.font_size = 30
	sub.position = Vector3(bx - inward * 0.07, 2.2, zc)
	sub.modulate = Color(0.82, 0.88, 0.82)
	sub.rotation.y = face_student
	add_child(sub)

func _build_door(wall_x: float, zc: float, face_pos_x: bool) -> void:
	# open wooden door (no collision -> always walkable), hinged on one side
	var pivot := Node3D.new()
	pivot.position = Vector3(wall_x, DOOR_H / 2.0, zc - (DOOR_W - 0.3) / 2.0)
	add_child(pivot)

	var slab := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(0.12, DOOR_H - 0.15, DOOR_W - 0.3)
	slab.mesh = dm
	slab.material_override = _make_material(Color(0.34, 0.21, 0.11))
	slab.position = Vector3(0, 0, (DOOR_W - 0.3) / 2.0)
	pivot.add_child(slab)

	# brass knob
	var knob := MeshInstance3D.new()
	var km := SphereMesh.new()
	km.radius = 0.08
	km.height = 0.16
	knob.mesh = km
	knob.material_override = _make_material(Color(0.9, 0.8, 0.3), 0.2)
	knob.position = Vector3(0.12, 0, DOOR_W - 0.55)
	pivot.add_child(knob)

	pivot.rotation_degrees.y = 68.0 if face_pos_x else -68.0

func _build_sign(wall_x: float, zc: float, sname: String, face_pos_x: bool) -> void:
	var y := 4.4
	var off := 0.32 if face_pos_x else -0.32
	var yaw := 90.0 if face_pos_x else -90.0
	# name plaque over the doorway
	_add_box(self, Vector3(0.12, 1.1, 3.4), Vector3(wall_x + off * 0.5, y, zc), WOOD_DARK, false)
	# engraved subject name (neutral, not colour-coded)
	var lbl := Label3D.new()
	lbl.text = sname
	lbl.font_size = 40
	lbl.width = 600
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl.position = Vector3(wall_x + off, y, zc)
	lbl.modulate = Color(0.96, 0.95, 0.90)
	lbl.outline_size = 10
	lbl.outline_modulate = Color.BLACK
	lbl.rotation_degrees.y = yaw
	add_child(lbl)
	# "CLASSROOM" tag plate
	var tag := Label3D.new()
	tag.text = "CLASSROOM"
	tag.font_size = 18
	tag.position = Vector3(wall_x + off, y + 0.62, zc)
	tag.modulate = Color(0.86, 0.86, 0.86)
	tag.outline_size = 6
	tag.outline_modulate = Color.BLACK
	tag.rotation_degrees.y = yaw
	add_child(tag)
	# subject doodle board beside the door at eye level
	_build_doodle(sname, wall_x + off, 2.7, zc + DOOR_W / 2.0 + 1.6, face_pos_x)

# ===========================================================================
#  SUBJECT DOODLES  (little 3-D icons mounted on the corridor wall)
# ===========================================================================
func _dplate(px: float, y: float, z: float, sy: float, sz: float, c: Color, em := 0.0, th := 0.07) -> void:
	# a thin relief plate on the wall (thin in x, sized in y and z)
	_add_box(self, Vector3(th, sy, sz), Vector3(px, y, z), c, false, em)

func _dmesh(px: float, y: float, z: float, mesh: Mesh, c: Color, em := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _make_material(c, em)
	mi.position = Vector3(px, y, z)
	add_child(mi)
	return mi

func _dcaption(subject: String, px: float, y: float, z: float, face_pos_x: bool) -> void:
	if not DOODLE_CAPTION.has(subject):
		return
	var l := Label3D.new()
	l.text = DOODLE_CAPTION[subject]
	l.font_size = 56
	l.modulate = Color(0.14, 0.15, 0.2)
	l.outline_size = 8
	l.outline_modulate = Color(0.97, 0.97, 0.97)
	l.position = Vector3(px + (0.06 if face_pos_x else -0.06), y, z)
	l.rotation_degrees.y = 90.0 if face_pos_x else -90.0
	add_child(l)

func _build_doodle(subject: String, ox: float, oy: float, oz: float, face_pos_x: bool) -> void:
	var s := 1.0 if face_pos_x else -1.0     # +x points toward the corridor for the left wing
	var px := ox + s * 0.08                  # doodle sits proud of the wall
	# light backing board
	_add_box(self, Vector3(0.06, 1.8, 1.8), Vector3(ox + s * 0.02, oy, oz), Color(0.97, 0.97, 0.95), false)
	match subject:
		"Chemistry":        _doodle_chem(px, oy, oz, s)
		"Physics":          _doodle_phys(px, oy, oz)
		"Biology":          _doodle_bio(px, oy, oz, s)
		"Mathematics":      _dcaption(subject, px, oy, oz, face_pos_x)
		"History":          _doodle_history(px, oy, oz, s, face_pos_x)
		"Literature":       _doodle_lit(px, oy, oz, s)
		"Computer Science": _doodle_cs(px, oy, oz, s)
		"Economics":        _doodle_econ(px, oy, oz, s, face_pos_x)

func _doodle_chem(px: float, y: float, z: float, s: float) -> void:
	# Erlenmeyer flask with green reagent + a blue test tube
	var cone := CylinderMesh.new(); cone.top_radius = 0.07; cone.bottom_radius = 0.34; cone.height = 0.55
	_dmesh(px, y - 0.05, z + 0.18, cone, Color(0.78, 0.88, 0.92), 0.05)
	var liq := CylinderMesh.new(); liq.top_radius = 0.22; liq.bottom_radius = 0.30; liq.height = 0.20
	_dmesh(px + s * 0.04, y - 0.18, z + 0.18, liq, Color(0.20, 0.85, 0.42), 0.55)
	var neck := CylinderMesh.new(); neck.top_radius = 0.07; neck.bottom_radius = 0.07; neck.height = 0.26
	_dmesh(px, y + 0.30, z + 0.18, neck, Color(0.80, 0.90, 0.94), 0.05)
	var tube := CylinderMesh.new(); tube.top_radius = 0.07; tube.bottom_radius = 0.07; tube.height = 0.52
	_dmesh(px, y - 0.04, z - 0.45, tube, Color(0.80, 0.90, 0.94), 0.05)
	var tliq := CylinderMesh.new(); tliq.top_radius = 0.065; tliq.bottom_radius = 0.065; tliq.height = 0.22
	_dmesh(px + s * 0.04, y - 0.16, z - 0.45, tliq, Color(0.25, 0.55, 0.95), 0.55)

func _doodle_phys(px: float, y: float, z: float) -> void:
	# nucleus + three orbit rings + a couple of electrons
	var nuc := SphereMesh.new(); nuc.radius = 0.13; nuc.height = 0.26
	_dmesh(px, y, z, nuc, Color(0.95, 0.45, 0.20), 0.6)
	for ang in [0.0, 60.0, 120.0]:
		var ring := TorusMesh.new(); ring.inner_radius = 0.42; ring.outer_radius = 0.47
		var mi := _dmesh(px, y, z, ring, Color(0.45, 0.70, 1.0), 0.3)
		mi.rotation_degrees = Vector3(ang, 0, 90)   # tilt each orbit, face the corridor
		mi.scale = Vector3(1.0, 1.0, 0.5)            # elliptical orbits
	var e := SphereMesh.new(); e.radius = 0.06; e.height = 0.12
	_dmesh(px + 0.05, y + 0.34, z + 0.18, e, Color(0.30, 0.85, 1.0), 0.7)
	_dmesh(px + 0.05, y - 0.30, z - 0.22, e, Color(0.30, 0.85, 1.0), 0.7)

func _doodle_bio(px: float, y: float, z: float, s: float) -> void:
	# potted plant with three leaves
	var pot := CylinderMesh.new(); pot.top_radius = 0.22; pot.bottom_radius = 0.16; pot.height = 0.26
	_dmesh(px, y - 0.34, z, pot, Color(0.72, 0.38, 0.24))
	var soil := CylinderMesh.new(); soil.top_radius = 0.20; soil.bottom_radius = 0.20; soil.height = 0.05
	_dmesh(px + s * 0.02, y - 0.22, z, soil, Color(0.25, 0.16, 0.10))
	_dplate(px, y + 0.05, z, 0.5, 0.06, Color(0.25, 0.60, 0.25))   # stem
	var leaf := SphereMesh.new(); leaf.radius = 0.15; leaf.height = 0.20
	var l1 := _dmesh(px + s * 0.03, y + 0.02, z + 0.18, leaf, Color(0.30, 0.72, 0.32)); l1.scale = Vector3(0.5, 0.55, 1.0)
	var l2 := _dmesh(px + s * 0.03, y + 0.20, z - 0.16, leaf, Color(0.34, 0.78, 0.36)); l2.scale = Vector3(0.5, 0.55, 1.0)
	var l3 := _dmesh(px + s * 0.03, y + 0.34, z + 0.04, leaf, Color(0.30, 0.72, 0.32)); l3.scale = Vector3(0.5, 0.75, 0.8)

func _doodle_history(px: float, y: float, z: float, s: float, face_pos_x: bool) -> void:
	# a little sailing ship + the date 1492
	_dplate(px, y - 0.30, z, 0.05, 0.95, Color(0.30, 0.50, 0.80))   # waterline
	_dplate(px, y - 0.14, z, 0.18, 0.72, Color(0.45, 0.28, 0.14))   # hull
	_dplate(px, y - 0.04, z, 0.10, 0.55, Color(0.52, 0.33, 0.17))   # deck
	_dplate(px, y + 0.24, z, 0.58, 0.05, Color(0.30, 0.20, 0.10))   # mast
	_dplate(px + s * 0.03, y + 0.26, z + 0.16, 0.42, 0.30, Color(0.95, 0.95, 0.92))  # sail
	_dcaption("History", px, y - 0.62, z, face_pos_x)

func _doodle_lit(px: float, y: float, z: float, s: float) -> void:
	# a neat stack of books + one standing volume
	var covers := [Color(0.55, 0.20, 0.18), Color(0.18, 0.30, 0.52), Color(0.50, 0.42, 0.20)]
	var yy := y - 0.24
	for i in range(3):
		var w: float = 0.62 - 0.05 * i
		_add_box(self, Vector3(0.34, 0.09, w), Vector3(px, yy, z + 0.03 * i), covers[i], false)
		_add_box(self, Vector3(0.30, 0.05, w - 0.05), Vector3(px - s * 0.03, yy + 0.01, z + 0.03 * i), Color(0.95, 0.93, 0.86), false)
		yy += 0.16
	_add_box(self, Vector3(0.30, 0.44, 0.10), Vector3(px, y + 0.34, z - 0.22), Color(0.28, 0.46, 0.30), false)

func _doodle_cs(px: float, y: float, z: float, s: float) -> void:
	# glowing monitor on a stand + a mouse
	_dplate(px, y + 0.10, z, 0.55, 0.75, Color(0.12, 0.12, 0.14), 0.0, 0.10)        # bezel
	_dplate(px + s * 0.07, y + 0.10, z, 0.44, 0.64, Color(0.20, 0.55, 0.95), 0.6)   # screen
	_dplate(px, y - 0.26, z, 0.20, 0.08, Color(0.20, 0.20, 0.22))                   # neck
	_dplate(px, y - 0.36, z, 0.04, 0.32, Color(0.20, 0.20, 0.22))                   # base
	_add_box(self, Vector3(0.22, 0.10, 0.16), Vector3(px, y - 0.34, z + 0.50), Color(0.85, 0.85, 0.88), false)  # mouse
	_dplate(px, y - 0.34, z + 0.34, 0.03, 0.18, Color(0.30, 0.30, 0.30))            # cable

func _doodle_econ(px: float, y: float, z: float, s: float, face_pos_x: bool) -> void:
	# rising bar chart + a small stack of gold coins + a "$"
	var bh := [0.26, 0.42, 0.60]
	for i in range(3):
		var h: float = bh[i]
		_add_box(self, Vector3(0.18, h, 0.16), Vector3(px, y - 0.40 + h / 2.0, z - 0.28 + 0.22 * i), Color(0.25, 0.60, 0.85), false, 0.15)
	var yy := y - 0.32
	for i in range(3):
		var coin := CylinderMesh.new(); coin.top_radius = 0.16; coin.bottom_radius = 0.16; coin.height = 0.05
		var mi := _dmesh(px, yy, z + 0.46, coin, Color(0.95, 0.78, 0.25), 0.3)
		mi.rotation_degrees = Vector3(0, 0, 90)   # face the coin toward the corridor
		yy += 0.07
	_dcaption("Economics", px, y + 0.42, z, face_pos_x)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.set_script(Player)
	player.position = Vector3(0, 1.2, 8)
	add_child(player)
	player.interact_pressed.connect(_on_interact)

# ===========================================================================
#  UI
# ===========================================================================
func _style_panel(p: Panel, c := Color(0.07, 0.09, 0.14, 0.95)) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.set_corner_radius_all(14)
	sb.set_border_width_all(2)
	sb.border_color = Color(1, 1, 1, 0.18)
	sb.set_content_margin_all(24)
	p.add_theme_stylebox_override("panel", sb)

func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)

	# Crosshair
	var cross := Label.new()
	cross.text = "+"
	cross.add_theme_font_size_override("font_size", 26)
	cross.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	cross.set_anchors_preset(Control.PRESET_CENTER)
	cross.position = Vector2(-8, -16)
	ui.add_child(cross)

	# HUD (top-left)
	hud_label = RichTextLabel.new()
	hud_label.bbcode_enabled = true
	hud_label.fit_content = true
	hud_label.scroll_active = false
	hud_label.custom_minimum_size = Vector2(360, 110)
	hud_label.position = Vector2(20, 16)
	ui.add_child(hud_label)

	# Interaction prompt (bottom-center)
	prompt_label = Label.new()
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 22)
	prompt_label.add_theme_color_override("font_color", Color(1, 0.95, 0.6))
	prompt_label.add_theme_color_override("font_outline_color", Color.BLACK)
	prompt_label.add_theme_constant_override("outline_size", 6)
	prompt_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	prompt_label.position = Vector2(-300, -90)
	prompt_label.custom_minimum_size = Vector2(600, 0)
	prompt_label.visible = false
	ui.add_child(prompt_label)

	_build_intro()
	_build_quiz_panel()
	_build_grad_panel()
	_update_hud()

func _build_intro() -> void:
	intro_panel = Panel.new()
	_style_panel(intro_panel)
	intro_panel.set_anchors_preset(Control.PRESET_CENTER)
	intro_panel.position = Vector2(-360, -240)
	intro_panel.custom_minimum_size = Vector2(720, 480)
	intro_panel.size = Vector2(720, 480)
	ui.add_child(intro_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 30
	v.offset_top = 26
	v.offset_right = -30
	v.offset_bottom = -26
	intro_panel.add_child(v)

	var title := Label.new()
	title.text = "🎓  COLLEGE SIMULATOR"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	v.add_child(title)

	var body := RichTextLabel.new()
	body.bbcode_enabled = true
	body.fit_content = true
	body.custom_minimum_size = Vector2(0, 300)
	body.text = "[center]Welcome, freshman!\n\n" \
		+ "Walk the corridor and step into the [b]8 classrooms[/b] — one per subject.\n" \
		+ "Inside each, a [b]professor[/b] waits at her desk to give you a tough\n" \
		+ "[b]oral exam[/b]. Sit down in the chair across from her and answer!\n\n" \
		+ "[b]Controls[/b]\n" \
		+ "[color=#9ad]W A S D[/color]  move    •    [color=#9ad]Mouse[/color]  look    •    [color=#9ad]Shift[/color]  sprint    •    [color=#9ad]Space[/color]  jump\n" \
		+ "[color=#9ad]Click the professor[/color] (or press [color=#9ad]E[/color]) to sit for the exam\n" \
		+ "[color=#9ad]1–4[/color] or click  answer    •    [color=#9ad]Esc[/color]  free the mouse\n\n" \
		+ "Pass [b]" + str(GRADUATE_AT) + " questions[/b] to GRADUATE. 🎓[/center]"
	v.add_child(body)

	var start := Button.new()
	start.text = "ENROLL  ▶"
	start.custom_minimum_size = Vector2(0, 52)
	start.add_theme_font_size_override("font_size", 24)
	start.pressed.connect(_start_game)
	v.add_child(start)

func _build_quiz_panel() -> void:
	quiz_panel = Panel.new()
	_style_panel(quiz_panel)
	quiz_panel.set_anchors_preset(Control.PRESET_CENTER)
	quiz_panel.position = Vector2(-400, -250)
	quiz_panel.custom_minimum_size = Vector2(800, 500)
	quiz_panel.size = Vector2(800, 500)
	quiz_panel.visible = false
	ui.add_child(quiz_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 30
	v.offset_top = 26
	v.offset_right = -30
	v.offset_bottom = -26
	quiz_panel.add_child(v)

	quiz_title = Label.new()
	quiz_title.add_theme_font_size_override("font_size", 28)
	quiz_title.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	v.add_child(quiz_title)

	quiz_question = Label.new()
	quiz_question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quiz_question.custom_minimum_size = Vector2(740, 70)
	quiz_question.add_theme_font_size_override("font_size", 22)
	v.add_child(quiz_question)

	for i in range(4):
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 46)
		b.add_theme_font_size_override("font_size", 19)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(_on_answer.bind(i))
		v.add_child(b)
		quiz_buttons.append(b)

	quiz_feedback = RichTextLabel.new()
	quiz_feedback.bbcode_enabled = true
	quiz_feedback.fit_content = true
	quiz_feedback.custom_minimum_size = Vector2(740, 80)
	v.add_child(quiz_feedback)

	quiz_continue = Button.new()
	quiz_continue.text = "Continue  ▶"
	quiz_continue.custom_minimum_size = Vector2(0, 46)
	quiz_continue.add_theme_font_size_override("font_size", 20)
	quiz_continue.pressed.connect(_next_question)
	quiz_continue.visible = false
	v.add_child(quiz_continue)

func _build_grad_panel() -> void:
	grad_panel = Panel.new()
	_style_panel(grad_panel, Color(0.06, 0.10, 0.06, 0.97))
	grad_panel.set_anchors_preset(Control.PRESET_CENTER)
	grad_panel.position = Vector2(-340, -200)
	grad_panel.custom_minimum_size = Vector2(680, 400)
	grad_panel.size = Vector2(680, 400)
	grad_panel.visible = false
	ui.add_child(grad_panel)

	grad_label = RichTextLabel.new()
	grad_label.bbcode_enabled = true
	grad_label.fit_content = true
	grad_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	grad_label.offset_left = 30
	grad_label.offset_top = 30
	grad_label.offset_right = -30
	grad_label.offset_bottom = -30
	grad_panel.add_child(grad_label)

# ===========================================================================
#  GAME FLOW
# ===========================================================================
func _start_game() -> void:
	intro_panel.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	player.can_move = true

func _update_hud() -> void:
	var gpa := 0.0
	if answered_count > 0:
		gpa = (float(correct_count) / float(answered_count)) * 4.0
	hud_label.text = "[b]🎓 College Simulator[/b]\n" \
		+ "Correct: [color=#7fdc7f]%d[/color] / %d to graduate\n" % [correct_count, GRADUATE_AT] \
		+ "Questions taken: %d\n" % answered_count \
		+ "Current GPA: [color=#ffd24d]%.2f[/color] / 4.00" % gpa

func _process(delta: float) -> void:
	# gently bob the "speak" icons above each teacher
	anim_t += delta
	for st in stations:
		st.marker.position.y = st.marker_y + sin(anim_t * 2.0) * 0.12

	if quiz_open or graduated or not player.can_move:
		prompt_label.visible = false
		return

	# find nearest station within range
	near_station = -1
	var best := 3.2
	var pp := player.global_position
	for i in range(stations.size()):
		var d := pp.distance_to(stations[i].pos + Vector3(0, 1, 0))
		if d < best:
			best = d
			near_station = i

	if near_station >= 0:
		var s = stations[near_station]
		var remaining := _remaining_in(s.name)
		if remaining > 0:
			prompt_label.text = "🖱 Click the %s professor to sit for your oral exam   (%d question%s left)" % \
				[s.name, remaining, "" if remaining == 1 else "s"]
		else:
			prompt_label.text = "✔ You have passed the %s oral exam!" % s.name
		prompt_label.visible = true
	else:
		prompt_label.visible = false

func _remaining_in(subject: String) -> int:
	var total: int = question_bank[subject].size()
	var done := 0
	for i in range(total):
		if answered.has("%s#%d" % [subject, i]):
			done += 1
	return total - done

func _on_interact() -> void:
	_begin_exam(near_station)

func _begin_exam(idx: int) -> void:
	if quiz_open or graduated or idx < 0:
		return
	if _remaining_in(stations[idx].name) <= 0:
		return
	var st = stations[idx]
	# the student walks over and sits down in the chair facing the teacher
	player.velocity = Vector3.ZERO
	player.position = st.seat
	player.rotation = Vector3(0, st.seat_yaw, 0)
	player.pitch = 0.0
	player.cam.rotation.x = 0.0
	player.cam.position.y = 1.18      # lower the eyeline -> seated pose
	_open_quiz(st.name)

func _open_quiz(subject: String) -> void:
	cur_subject = subject
	quiz_open = true
	player.can_move = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	prompt_label.visible = false
	quiz_panel.visible = true
	_next_question()

func _next_question() -> void:
	# pick first unanswered question in the subject
	cur_qidx = -1
	var qs: Array = question_bank[cur_subject]
	for i in range(qs.size()):
		if not answered.has("%s#%d" % [cur_subject, i]):
			cur_qidx = i
			break

	if cur_qidx == -1:
		_close_quiz()
		return

	cur_answered = false
	var qd: Dictionary = qs[cur_qidx]
	quiz_title.text = "🗣 Oral Exam — %s" % cur_subject
	quiz_question.text = qd.q

	# shuffle option order
	cur_order = [0, 1, 2, 3]
	cur_order.shuffle()
	for btn_i in range(4):
		var opt_i: int = cur_order[btn_i]
		var b: Button = quiz_buttons[btn_i]
		b.text = "%d.  %s" % [btn_i + 1, qd.opts[opt_i]]
		b.disabled = false
		b.modulate = Color.WHITE

	quiz_feedback.text = ""
	quiz_continue.visible = false

func _on_answer(btn_i: int) -> void:
	if not quiz_open or cur_answered or cur_qidx < 0:
		return
	cur_answered = true
	answered["%s#%d" % [cur_subject, cur_qidx]] = true
	answered_count += 1

	var qd: Dictionary = question_bank[cur_subject][cur_qidx]
	var chosen_opt: int = cur_order[btn_i]
	var correct_opt: int = qd.correct
	var is_right := chosen_opt == correct_opt

	# find which button holds the correct option
	var correct_btn := cur_order.find(correct_opt)

	for i in range(4):
		quiz_buttons[i].disabled = true
		if i == correct_btn:
			quiz_buttons[i].modulate = Color(0.5, 1.0, 0.5)
		elif i == btn_i:
			quiz_buttons[i].modulate = Color(1.0, 0.5, 0.5)
		else:
			quiz_buttons[i].modulate = Color(0.7, 0.7, 0.7)

	if is_right:
		correct_count += 1
		quiz_feedback.text = "[color=#7fdc7f][b]✔ Correct![/b][/color]  %s" % qd.exp
	else:
		quiz_feedback.text = "[color=#ff8080][b]✘ Incorrect.[/b][/color]  The answer is [b]%s[/b].\n%s" \
			% [qd.opts[correct_opt], qd.exp]

	_update_hud()
	quiz_continue.visible = true

	if correct_count >= GRADUATE_AT and not graduated:
		quiz_continue.text = "🎓 GRADUATE!"

func _close_quiz() -> void:
	quiz_open = false
	quiz_panel.visible = false
	player.cam.position.y = 1.65      # stand back up
	if correct_count >= GRADUATE_AT:
		_graduate()
		return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	player.can_move = true

func _graduate() -> void:
	if graduated:
		return
	graduated = true
	quiz_open = false
	quiz_panel.visible = false
	prompt_label.visible = false
	player.can_move = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var gpa := (float(correct_count) / float(max(answered_count, 1))) * 4.0
	var honors := "Summa Cum Laude" if gpa >= 3.8 else ("Magna Cum Laude" if gpa >= 3.5 else ("Cum Laude" if gpa >= 3.0 else "Pass"))
	grad_label.text = "[center][color=#ffd24d][b]🎓  CONGRATULATIONS!  🎓[/b][/color]\n\n" \
		+ "You have GRADUATED from\n[b]Claude State University[/b]!\n\n" \
		+ "Questions answered: [b]%d[/b]\n" % answered_count \
		+ "Correct: [color=#7fdc7f][b]%d[/b][/color]\n" % correct_count \
		+ "Final GPA: [color=#ffd24d][b]%.2f / 4.00[/b][/color]\n" % gpa \
		+ "Honors: [b]%s[/b]\n\n" % honors \
		+ "[i]Press Esc to free your mouse. Diploma not legally binding. 😉[/i][/center]"
	grad_panel.visible = true

func _input(event: InputEvent) -> void:
	# Click the professor to begin the oral exam
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not quiz_open and not graduated and player.can_move:
			_begin_exam(near_station)
			return
	if event is InputEventKey and event.pressed and not event.echo:
		# Esc frees / recaptures the mouse
		if event.keycode == KEY_ESCAPE:
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			elif not quiz_open and not graduated and not intro_panel.visible:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		# number keys answer during a quiz
		if quiz_open and not cur_answered:
			if event.keycode == KEY_1:
				_on_answer(0)
			elif event.keycode == KEY_2:
				_on_answer(1)
			elif event.keycode == KEY_3:
				_on_answer(2)
			elif event.keycode == KEY_4:
				_on_answer(3)
