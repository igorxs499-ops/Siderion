class_name SiderionLoadingScreen
extends Node
## Tela reutilizável. Uma instância carrega um destino e se libera após o fade.

const ORBIT_SECONDS: float = 8.0
const ORBIT_START_DELAY: float = 0.35
const MAX_ADVANCE_PER_SECOND: float = 0.7

const FACTS: PackedStringArray = [
	"A luz do Sol leva cerca de 8 minutos para chegar à Terra.",
	"A luz da estrela mais próxima do Sol leva mais de 4 anos para chegar aqui.",
	"O espaço entre as estrelas contém gás e poeira, mesmo nas regiões mais escuras.",
	"O brilho de uma atmosfera vista de lado revela uma camada fina sobre o planeta.",
]

@export_file("*.tscn") var target_scene: String
@export var context_resources: PackedStringArray = PackedStringArray()
@export var auto_start: bool = true
@export var load_on_main_thread: bool = false

var real_progress: float = 0.0
var _elapsed: float = 0.0
var _scene_path: String
var _context_paths: PackedStringArray
var _pending: Array[String] = []
var _assets: Dictionary[String, Resource] = {}
var _progress_by_path: Dictionary[String, float] = {}
var _failed_paths: Array[String] = []
var _running: bool = false
var _leaving: bool = false
var _chimed: bool = false
var _orbit_elapsed: float = 0.0
var _load_not_before: float = 0.0
var _retry_touch: int = -1
var _ready_scene: PackedScene

@onready var _backdrop: ColorRect = $Canvas/Viewport/BlackBackdrop
@onready var _plate: TextureRect = $Canvas/Viewport/Orbit
@onready var _material: ShaderMaterial = _plate.material as ShaderMaterial
@onready var _logo: TextureRect = $Canvas/Viewport/Wordmark
@onready var _panel: Control = $Canvas/Viewport/Readout
@onready var _curtain: ColorRect = $Canvas/Viewport/Curtain
@onready var _status: Label = $Canvas/Viewport/Readout/Status
@onready var _percent: Label = $Canvas/Viewport/Readout/Percentage
@onready var _fact: Label = $Canvas/Viewport/Readout/Fact
@onready var _bar: SiderionOrbitProgress = $Canvas/Viewport/Readout/Line
@onready var _retry_button: Button = $Canvas/Viewport/Readout/Retry
@onready var _ambient: AudioStreamPlayer = $Ambient
@onready var _reveal_sound: AudioStreamPlayer = $Reveal


func _ready() -> void:
	_retry_button.pressed.connect(_retry)
	_retry_button.gui_input.connect(_retry_gui_input)
	_start_intro()
	if auto_start:
		begin(target_scene, context_resources)


## Com auto_start desligado, chame begin depois de incluir a tela na árvore.
func begin(scene_path: String, warm_resources: PackedStringArray = PackedStringArray()) -> void:
	if _running or _leaving or _ready_scene != null:
		return
	_scene_path = scene_path
	_context_paths = warm_resources.duplicate()
	_pending.clear()
	_assets.clear()
	_progress_by_path.clear()
	_failed_paths.clear()
	_retry_button.hide()
	_fact.text = ""
	_fact.modulate.a = 0.0
	real_progress = 0.0
	_orbit_elapsed = 0.0
	_load_not_before = _elapsed + ORBIT_START_DELAY
	_bar.fraction = 0.0
	_percent.text = "0%"
	_status.text = "Inicializando sistemas…"

	var paths: PackedStringArray = PackedStringArray([scene_path])
	for path: String in warm_resources:
		if not paths.has(path):
			paths.append(path)
	for path: String in paths:
		var hint: String = "PackedScene" if path == scene_path else ""
		_progress_by_path[path] = 0.0
		if not ResourceLoader.exists(path, hint):
			_failed_paths.append(path)
		elif load_on_main_thread or ResourceLoader.load_threaded_request(path, hint) == OK:
			_pending.append(path)
		else:
			_failed_paths.append(path)
	_running = not _pending.is_empty()
	if not _failed_paths.is_empty():
		_show_failure()
	elif _running:
		_status.text = "Carregando cena de destino…"


func _start_intro() -> void:
	var intro: Tween = create_tween().set_parallel(true)
	intro.tween_property(_material, "shader_parameter/sky", 1.0, 1.1).from(0.0).set_trans(Tween.TRANS_SINE)
	intro.tween_property(_material, "shader_parameter/reveal", 1.0, 1.65).from(0.0).set_delay(0.30).set_trans(Tween.TRANS_SINE)
	intro.tween_property(_logo, "modulate:a", 1.0, 1.15).from(0.0).set_delay(0.61).set_trans(Tween.TRANS_SINE)
	intro.tween_property(_panel, "modulate:a", 1.0, 0.5).from(0.0).set_delay(0.15)
	var ambience: AudioStreamOggVorbis = _ambient.stream as AudioStreamOggVorbis
	ambience.loop = true
	_ambient.play()


func _process(delta: float) -> void:
	_elapsed += delta
	_material.set_shader_parameter("orbit_time", _elapsed)
	if not _chimed and _logo.modulate.a >= 0.25:
		_chimed = true
		_reveal_sound.play()
	if _running:
		if load_on_main_thread:
			_load_next_resource()
		else:
			_poll_resources()
	if (_running or _ready_scene != null) and _failed_paths.is_empty() and not _leaving:
		_update_orbit(delta)
	if (_running or _ready_scene != null) and _failed_paths.is_empty() and not _leaving and _elapsed >= 4.5:
		var index: int = int((_elapsed - 4.5) / 7.0) % FACTS.size()
		_fact.text = FACTS[index]
		_fact.modulate.a = move_toward(_fact.modulate.a, 1.0, delta * 1.5)


func _load_next_resource() -> void:
	# Draw the opening before loading the small startup scene on the main thread.
	if _elapsed < _load_not_before:
		return
	var path: String = _pending.pop_front()
	var hint: String = "PackedScene" if path == _scene_path else ""
	_store_asset(path, ResourceLoader.load(path, hint))
	_update_load_status()


func _poll_resources() -> void:
	var remaining: Array[String] = []
	for path: String in _pending:
		var report: Array = []
		var state: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(path, report)
		match state:
			ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				if not report.is_empty():
					_progress_by_path[path] = clampf(float(report[0]), 0.0, 0.99)
				remaining.append(path)
			ResourceLoader.THREAD_LOAD_LOADED:
				_store_asset(path, ResourceLoader.load_threaded_get(path))
			_:
				if state == ResourceLoader.THREAD_LOAD_FAILED:
					ResourceLoader.load_threaded_get(path)
				_failed_paths.append(path)

	_pending = remaining
	_update_load_status()


func _store_asset(path: String, asset: Resource) -> void:
	if asset == null:
		_failed_paths.append(path)
		return
	_assets[path] = asset
	_progress_by_path[path] = 1.0


func _update_load_status() -> void:
	var total: float = 0.0
	for path: String in _progress_by_path:
		total += _progress_by_path[path]
	if not _progress_by_path.is_empty():
		real_progress = maxf(real_progress, total / float(_progress_by_path.size()))
	_running = not _pending.is_empty()
	if not _failed_paths.is_empty():
		_show_failure()
	elif _running and _assets.has(_scene_path):
		_status.text = "Preparando recursos do destino…"
	elif not _running:
		var scene: PackedScene = _assets.get(_scene_path) as PackedScene
		if scene == null or not scene.can_instantiate():
			_failed_paths.append(_scene_path)
			_show_failure()
			return
		real_progress = 1.0
		_ready_scene = scene
		_status.text = "Em trajetória para a Terra…"


func _update_orbit(delta: float) -> void:
	_orbit_elapsed += delta
	var journey: float = clampf((_orbit_elapsed - ORBIT_START_DELAY) / ORBIT_SECONDS, 0.0, 1.0)
	var target: float = minf(journey, real_progress)
	var next: float = move_toward(_bar.fraction, target, MAX_ADVANCE_PER_SECOND * delta)
	if next != _bar.fraction:
		_bar.fraction = next
		_percent.text = "%d%%" % floori(next * 100.0)
	if _bar.fraction == 1.0 and _ready_scene != null:
		_leaving = true
		_status.text = "Destino pronto."
		_open_destination.call_deferred(_ready_scene)


func _show_failure() -> void:
	_status.text = "Não foi possível abrir o destino."
	_fact.text = "Verifique os arquivos da instalação e tente novamente."
	_fact.modulate.a = 1.0
	_retry_button.show()
	_retry_button.disabled = _running
	if not _running:
		_assets.clear()


func _retry() -> void:
	begin(_scene_path, _context_paths)


func _retry_gui_input(event: InputEvent) -> void:
	if not event is InputEventScreenTouch or _retry_button.disabled:
		return
	if event.pressed and _retry_touch < 0:
		_retry_touch = event.index
		_retry_button.accept_event()
	elif not event.pressed and event.index == _retry_touch:
		_retry_touch = -1
		_retry_button.accept_event()
		if not event.canceled and Rect2(Vector2.ZERO, _retry_button.size).has_point(event.position):
			_retry()


func _open_destination(scene: PackedScene) -> void:
	var tree: SceneTree = get_tree()
	var previous: Node = tree.current_scene
	var destination: Node = scene.instantiate()
	if destination == null:
		_leaving = false
		_ready_scene = null
		_failed_paths.append(_scene_path)
		_show_failure()
		return
	if previous != null and previous != self and previous.is_ancestor_of(self):
		reparent(tree.root)
	tree.root.add_child(destination)
	tree.current_scene = destination
	if previous != null and previous != self:
		previous.queue_free()

	# A cortina separa o quadro espacial da recepção.
	var transition: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	transition.tween_property(_curtain, "modulate:a", 1.0, 0.36).set_ease(Tween.EASE_IN)
	transition.tween_callback(_hide_artwork)
	transition.tween_property(_curtain, "modulate:a", 0.0, 0.32).set_ease(Tween.EASE_OUT)
	transition.tween_callback(_finish)

	var audio_fade: Tween = create_tween().set_parallel(true)
	audio_fade.tween_property(_ambient, "volume_db", -60.0, 0.68)
	audio_fade.tween_property(_reveal_sound, "volume_db", -60.0, 0.68)


func _hide_artwork() -> void:
	_backdrop.hide()
	_plate.hide()
	_logo.hide()
	_panel.hide()


func _finish() -> void:
	_ambient.stop()
	_reveal_sound.stop()
	_assets.clear()
	queue_free()
