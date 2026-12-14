class_name Board
extends RefCounted

## Logika papan 5x5 dan aturan gerak.
## Tidak bergantung pada Node atau gambar, jadi bisa dites langsung.

const SIZE := 5

const PAWN := 1
const ROOK := 2
const BISHOP := 3
const QUEEN := 4

const VALUE := {
	PAWN: 1,
	BISHOP: 3,
	ROOK: 5,
	QUEEN: 9,
}

const TIMEOUT_TURNS := 30

## cells[y][x] = null atau {"type": int, "player": 1 atau 2}
var cells: Array = []
var current_player: int = 1
var moves_without_capture: int = 0


func _init() -> void:
	clear()


func clear() -> void:
	cells = []
	for y in SIZE:
		var row: Array = []
		for x in SIZE:
			row.append(null)
		cells.append(row)
	current_player = 1
	moves_without_capture = 0


func setup() -> void:
	clear()
	# Baris belakang: Rook, Bishop, Queen (ratu), Bishop, Rook
	var back_row := [ROOK, BISHOP, QUEEN, BISHOP, ROOK]
	for x in SIZE:
		cells[4][x] = _make_piece(back_row[x], 1)
		cells[0][x] = _make_piece(back_row[x], 2)
		cells[3][x] = _make_piece(PAWN, 1)
		cells[1][x] = _make_piece(PAWN, 2)


func _make_piece(type: int, player: int) -> Dictionary:
	return {"type": type, "player": player}


func _in_bounds(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.x < SIZE and pos.y >= 0 and pos.y < SIZE


func piece_at(pos: Vector2i) -> Dictionary:
	if not _in_bounds(pos):
		return {}
	var p = cells[pos.y][pos.x]
	if p == null:
		return {}
	return p


func is_empty(pos: Vector2i) -> bool:
	return piece_at(pos).is_empty()


func set_piece(pos: Vector2i, type: int, player: int) -> void:
	if _in_bounds(pos):
		cells[pos.y][pos.x] = _make_piece(type, player)


func clear_piece(pos: Vector2i) -> void:
	if _in_bounds(pos):
		cells[pos.y][pos.x] = null


func _directions(type: int) -> Array:
	match type:
		ROOK:
			return [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
		BISHOP:
			return [Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]
		QUEEN:
			return [
				Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
				Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1),
			]
		_:
			return []


func _promotes(to: Vector2i, type: int, player: int) -> bool:
	if type != PAWN:
		return false
	var last_row := 0 if player == 1 else SIZE - 1
	return to.y == last_row


func _make_move(from: Vector2i, to: Vector2i, captured: int, promotes: bool) -> Dictionary:
	return {"from": from, "to": to, "captured": captured, "promotes": promotes}


func _moves_for(from: Vector2i, type: int, player: int) -> Array:
	var moves: Array = []
	if type == PAWN:
		_add_pawn_moves(moves, from, player)
		return moves

	for dir in _directions(type):
		var pos: Vector2i = from + dir
		while _in_bounds(pos):
			var target = cells[pos.y][pos.x]
			if target == null:
				moves.append(_make_move(from, pos, 0, _promotes(pos, type, player)))
			else:
				if target["player"] != player:
					moves.append(_make_move(from, pos, target["type"], _promotes(pos, type, player)))
				break
			pos += dir
	return moves


func _add_pawn_moves(moves: Array, from: Vector2i, player: int) -> void:
	var direction := -1 if player == 1 else 1

	# Pion maju satu langkah kalau kotaknya kosong.
	var forward: Vector2i = from + Vector2i(0, direction)
	if _in_bounds(forward) and cells[forward.y][forward.x] == null:
		moves.append(_make_move(from, forward, 0, _promotes(forward, PAWN, player)))

	# Pion menangkap hanya menyilang.
	for dx in [-1, 1]:
		var to: Vector2i = from + Vector2i(dx, direction)
		if _in_bounds(to):
			var target = cells[to.y][to.x]
			if target != null and target["player"] != player:
				moves.append(_make_move(from, to, target["type"], _promotes(to, PAWN, player)))


## Semua langkah sah untuk bidak di `from` milik `player`.
func get_moves(from: Vector2i, player: int = -1) -> Array:
	if player == -1:
		player = current_player
	if not _in_bounds(from):
		return []
	var p = cells[from.y][from.x]
	if p == null or p["player"] != player:
		return []
	return _moves_for(from, p["type"], player)


func has_legal_moves(player: int) -> bool:
	for y in SIZE:
		for x in SIZE:
			var p = cells[y][x]
			if p != null and p["player"] == player:
				if not _moves_for(Vector2i(x, y), p["type"], player).is_empty():
					return true
	return false


## Mencoba bergerak. Kembalikan {"ok": true, ...} atau {"ok": false, "reason": ...}.
func try_move(from: Vector2i, to: Vector2i) -> Dictionary:
	if not _in_bounds(from) or not _in_bounds(to):
		return _fail("Kotak di luar papan")

	var p = cells[from.y][from.x]
	if p == null:
		return _fail("Tidak ada bidak di kotak awal")
	if p["player"] != current_player:
		return _fail("Bukan giliran bidak itu")

	for m in get_moves(from, current_player):
		if m["to"] != to:
			continue

		var captured_type := 0
		if cells[to.y][to.x] != null:
			captured_type = cells[to.y][to.x]["type"]

		cells[to.y][to.x] = _make_piece(QUEEN if m["promotes"] else p["type"], p["player"])
		cells[from.y][from.x] = null

		if captured_type != 0:
			moves_without_capture = 0
		else:
			moves_without_capture += 1

		current_player = 3 - current_player
		return {
			"ok": true,
			"from": from,
			"to": to,
			"captured": captured_type,
			"promotes": m["promotes"],
		}

	return _fail("Tidak ada langkah sah dari kotak itu")


func _fail(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason}


## Kalau tidak ada langkah sah, giliran langsung lewat.
func pass_turn() -> void:
	current_player = 3 - current_player
	moves_without_capture += 1


func count_pieces(player: int) -> int:
	var n := 0
	for y in SIZE:
		for x in SIZE:
			var p = cells[y][x]
			if p != null and p["player"] == player:
				n += 1
	return n


func _total_value(player: int) -> int:
	var total := 0
	for y in SIZE:
		for x in SIZE:
			var p = cells[y][x]
			if p != null and p["player"] == player:
				total += VALUE[p["type"]]
	return total


## 0 = masih berjalan, 1 = pemain 1 menang, 2 = pemain 2 menang.
func winner() -> int:
	if count_pieces(2) == 0:
		return 1
	if count_pieces(1) == 0:
		return 2
	if moves_without_capture >= TIMEOUT_TURNS:
		var s1 := _total_value(1)
		var s2 := _total_value(2)
		if s1 > s2:
			return 1
		if s2 > s1:
			return 2
	return 0