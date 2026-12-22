extends Node
## ÁUDIO (autoload "Audio")
## Toca músicas e efeitos pelo NOME do arquivo, sem extensão.
##   Audio.play_music("circo")   -> procura res://audio/musica/circo.ogg / .wav / .mp3
##   Audio.play_sfx("passo")     -> procura res://audio/sfx/passo.ogg / .wav / .mp3
## Para trocar um som, basta colocar um arquivo com o MESMO nome na pasta
## (pode apagar o .wav provisório e colocar um .ogg com o mesmo nome).
##
## VOLUME: há três canais (Geral, Música, Efeitos), ajustáveis no menu Opções e na pausa.
## As escolhas ficam salvas no computador do jogador (user://config.cfg).
##
## PAUSA: a música para quando o jogo pausa e continua do mesmo ponto depois.
##
## MÚSICA ABAIXA SOZINHA: quando toca um som "musical" (lista DUCK_SFX), a música de
## fundo abaixa enquanto ele toca e volta depois, para os sons não se misturarem.

const EXTS := [".ogg", ".wav", ".mp3"]
const MUSIC_DB := -6.0
const DUCK_DB := -18.0 ## quanto a música abaixa quando outro som musical toca
const DUCK_SFX := ["caixinha_musica", "aplausos", "portao_parede", "grito_crianca", "rodada_completa"]
const CONFIG_PATH := "user://config.cfg"
const BUSES := {"geral": "Master", "musica": "Musica", "efeitos": "Efeitos"}
const DEFAULTS := {"geral": 0.8, "musica": 0.6, "efeitos": 0.8}

var current_music: String = ""
var _music: AudioStreamPlayer
var _sfx: Array[AudioStreamPlayer] = []
var _duck_count := 0
var _ducked_manual := false
var _music_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus("Musica")
	_ensure_bus("Efeitos")
	_music = AudioStreamPlayer.new()
	_music.bus = "Musica"
	_music.volume_db = MUSIC_DB
	_music.process_mode = Node.PROCESS_MODE_PAUSABLE # a música pausa junto com o jogo
	add_child(_music)
	_music.finished.connect(_on_music_finished)
	for i in 10:
		var p := AudioStreamPlayer.new()
		p.bus = "Efeitos"
		add_child(p)
		_sfx.append(p)
	_load_settings()


# ---------------------------------------------------------------- volume
func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var idx := AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, bus_name)
	AudioServer.set_bus_send(idx, "Master")


## channel: "geral", "musica" ou "efeitos". value: 0.0 a 1.0
func set_volume(channel: String, value: float, save := true) -> void:
	var idx := AudioServer.get_bus_index(BUSES[channel])
	value = clampf(value, 0.0, 1.0)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(value, 0.0001)))
	AudioServer.set_bus_mute(idx, value <= 0.01)
	if save:
		_save_settings()


func get_volume(channel: String) -> float:
	var idx := AudioServer.get_bus_index(BUSES[channel])
	if AudioServer.is_bus_mute(idx):
		return 0.0
	return db_to_linear(AudioServer.get_bus_volume_db(idx))


func _load_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(CONFIG_PATH)
	for ch in BUSES:
		set_volume(ch, cfg.get_value("audio", ch, DEFAULTS[ch]), false)


func _save_settings() -> void:
	var cfg := ConfigFile.new()
	for ch in BUSES:
		cfg.set_value("audio", ch, get_volume(ch))
	cfg.save(CONFIG_PATH)


# ---------------------------------------------------------------- música
func _find(folder: String, file_name: String) -> String:
	for e in EXTS:
		var path: String = folder + file_name + e
		if ResourceLoader.exists(path):
			return path
	return ""


func play_music(file_name: String) -> void:
	if file_name == current_music and _music.playing:
		return
	current_music = file_name
	var path := _find("res://audio/musica/", file_name)
	if path == "":
		_music.stop()
		return
	_music.stream = load(path)
	_set_music_db(_target_db(), 0.0)
	_music.play()


func stop_music(fade_time: float = 0.0) -> void:
	current_music = ""
	if fade_time > 0.0 and _music.playing:
		_set_music_db(-40.0, fade_time)
		await _music_tween.finished
		if current_music != "":
			return # outra música começou durante o fade
	_music.stop()
	_set_music_db(_target_db(), 0.0)


## Abaixa (true) ou volta (false) a música. Usado no boss enquanto as notas tocam.
func duck_music(on: bool) -> void:
	_ducked_manual = on
	_set_music_db(_target_db(), 0.4)


func _target_db() -> float:
	return MUSIC_DB + (DUCK_DB if (_ducked_manual or _duck_count > 0) else 0.0)


func _set_music_db(db: float, time: float) -> void:
	if _music_tween and _music_tween.is_valid():
		_music_tween.kill()
	_music_tween = create_tween()
	_music_tween.tween_property(_music, "volume_db", db, maxf(time, 0.01))


func _on_music_finished() -> void:
	if current_music != "":
		_music.play() # repete a música (loop)


# ---------------------------------------------------------------- efeitos
func play_sfx(file_name: String, pitch: float = 1.0, volume_db: float = 0.0) -> void:
	var path := _find("res://audio/sfx/", file_name)
	if path == "":
		return
	var player: AudioStreamPlayer = _sfx[0]
	for p in _sfx:
		if not p.playing:
			player = p
			break
	var stream: AudioStream = load(path)
	player.stream = stream
	player.pitch_scale = pitch
	player.volume_db = volume_db
	player.play()
	if file_name in DUCK_SFX:
		_duck_for(stream.get_length() / pitch)


func _duck_for(seconds: float) -> void:
	_duck_count += 1
	_set_music_db(_target_db(), 0.25)
	await get_tree().create_timer(seconds).timeout
	_duck_count = maxi(0, _duck_count - 1)
	_set_music_db(_target_db(), 0.8)
