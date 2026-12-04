extends Node

signal sanity_changed(value: int)
signal memory_changed(value: int)
signal calm_changed(on: bool)    # true = mode tenang (dialog/puzzle)
signal died   

const MAX_SANITY := 100
const MAX_MEMORY := 10

var sanity := MAX_SANITY
var memory := MAX_MEMORY
var camera_mode := false
var skillcheck_active := false
var previous_scene := ""     # scene sebelumnya, dipakai untuk keluar dari loker
var threat_active := false
var stage_selesai := 0
var tutorial_201 := 0   # 0 = belum, 1 = ancaman terjadi, 2 = selesai
var punya_kaset := false
var punya_kunci := false
var senter_diberi := false
var simon_round := 0
var simon_seq: Array[int] = []
var simon_scare := false
var ronde_204 := 0
var kertas_dilihat := false
var kaset_dipasang := false
var punya_balok := false
var balok_rot: Array[int] = []
var balok_terpasang := false
var box_terbuka := false
var relief_punya: Array[bool] = [false, false, false, false, false, false, false, false, false]
var relief_pos: Array[Vector2] = []
var relief_pas: Array[bool] = [false, false, false, false, false, false, false, false, false]
var topi_terbuka := false
var punya_topi := false
var topi_diberikan := false
var narrative_flags: Dictionary = {}
var _calm := 0    # penghitung, supaya dialog dan puzzle bisa bersamaan
var is_dead := false

func selesaikan_stage(nomor: int) -> void:
	stage_selesai = max(stage_selesai, nomor)
	
func calm_begin() -> void:
	_calm += 1
	if _calm == 1:
		calm_changed.emit(true)

func calm_end() -> void:
	if _calm == 0:
		return
	_calm -= 1
	if _calm == 0:
		calm_changed.emit(false)

func is_calm() -> bool:
	return _calm > 0

func lose_sanity(amount: int) -> void:
	if is_dead:
		return
	sanity = max(0, sanity - amount)
	sanity_changed.emit(sanity)
	print("Sanity: ", sanity)
	if sanity == 0:
		game_over()

func use_memory() -> bool:
	if memory <= 0:
		return false
	memory -= 1
	memory_changed.emit(memory)
	print("Memori: ", memory)
	return true

func game_over() -> void:
	if is_dead:
		return
	is_dead = true
	print("GAME OVER")
	died.emit()

# Reset penuh: dipanggil saat mulai game baru dari menu utama.
func reset() -> void:
	sanity = MAX_SANITY
	stage_selesai = 0
	tutorial_201 = 0
	punya_kaset = false
	punya_kunci = false
	kaset_dipasang = false
	senter_diberi = false
	simon_round = 0
	simon_seq.clear()
	ronde_204 = 0
	kertas_dilihat = false
	punya_balok = false
	balok_rot.clear()
	balok_terpasang = false
	box_terbuka = false
	relief_punya.fill(false)
	relief_pos.clear()
	relief_pas.fill(false)
	topi_terbuka = false
	punya_topi = false
	topi_diberikan = false
	narrative_flags.clear()
	_clear_state()
	simon_scare = false

# Coba lagi setelah game over: sanity penuh lagi, progres stage tetap.
# (Mau ulang dari awal? ganti pemanggilnya di game_over.gd menjadi GameState.reset())
func retry() -> void:
	sanity = MAX_SANITY
	_clear_state()

func _clear_state() -> void:
	is_dead = false
	threat_active = false
	skillcheck_active = false
	previous_scene = ""
	if _calm > 0:
		_calm = 0
		calm_changed.emit(false)
	sanity_changed.emit(sanity)
