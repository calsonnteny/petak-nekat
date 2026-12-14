extends GutTest

## Test logika papan. Tidak buka window, tidak pakai gambar.

const BoardScript = preload("res://scripts/board.gd")

var board


func before_each() -> void:
	board = BoardScript.new()
	board.setup()


func _move_to(moves: Array, to: Vector2i) -> Dictionary:
	for m in moves:
		if m["to"] == to:
			return m
	return {}


func _clear_and_place(pieces: Array) -> void:
	board.clear()
	for p in pieces:
		board.set_piece(p["pos"], p["type"], p["player"])


func test_setup_punya_sepuluh_bidak_per_pihak() -> void:
	assert_eq(board.count_pieces(1), 10)
	assert_eq(board.count_pieces(2), 10)
	assert_eq(board.winner(), 0)


func test_pion_maju_satu_langkah() -> void:
	var moves: Array = board.get_moves(Vector2i(0, 3))
	assert_eq(moves.size(), 1)
	assert_eq(moves[0]["to"], Vector2i(0, 2))
	assert_eq(moves[0]["captured"], 0)


func test_pion_tidak_bisa_maju_balik() -> void:
	_clear_and_place([
		{"pos": Vector2i(0, 2), "type": BoardScript.PAWN, "player": 1},
	])
	var moves: Array = board.get_moves(Vector2i(0, 2))
	assert_eq(moves.size(), 1)
	assert_eq(moves[0]["to"], Vector2i(0, 1))


func test_pion_menangkap_menyilang() -> void:
	_clear_and_place([
		{"pos": Vector2i(0, 2), "type": BoardScript.PAWN, "player": 1},
		{"pos": Vector2i(1, 1), "type": BoardScript.PAWN, "player": 2},
	])
	var moves: Array = board.get_moves(Vector2i(0, 2))
	assert_eq(moves.size(), 2)
	var capture := _move_to(moves, Vector2i(1, 1))
	assert_false(capture.is_empty())
	assert_eq(capture["captured"], BoardScript.PAWN)


func test_pion_tidak_menangkap_depan() -> void:
	_clear_and_place([
		{"pos": Vector2i(0, 2), "type": BoardScript.PAWN, "player": 1},
		{"pos": Vector2i(0, 1), "type": BoardScript.PAWN, "player": 2},
	])
	assert_eq(board.get_moves(Vector2i(0, 2)).size(), 0)


func test_rook_bergerak_lurus_sampai_terhalang() -> void:
	_clear_and_place([
		{"pos": Vector2i(2, 2), "type": BoardScript.ROOK, "player": 1},
	])
	assert_eq(board.get_moves(Vector2i(2, 2)).size(), 8)

	board.set_piece(Vector2i(2, 3), BoardScript.ROOK, 2)
	var moves: Array = board.get_moves(Vector2i(2, 2))
	assert_eq(moves.size(), 7)
	assert_true(_move_to(moves, Vector2i(2, 4)).is_empty())


func test_bishop_bergerak_menyilang() -> void:
	_clear_and_place([
		{"pos": Vector2i(2, 2), "type": BoardScript.BISHOP, "player": 1},
	])
	assert_eq(board.get_moves(Vector2i(2, 2)).size(), 8)

	board.set_piece(Vector2i(3, 3), BoardScript.PAWN, 2)
	var moves: Array = board.get_moves(Vector2i(2, 2))
	assert_eq(moves.size(), 7)
	assert_true(_move_to(moves, Vector2i(3, 3))["captured"] == BoardScript.PAWN)
	assert_true(_move_to(moves, Vector2i(4, 4)).is_empty())


func test_queen_bergerak_lurus_dan_menyilang() -> void:
	_clear_and_place([
		{"pos": Vector2i(2, 2), "type": BoardScript.QUEEN, "player": 1},
	])
	assert_eq(board.get_moves(Vector2i(2, 2)).size(), 16)


func test_tidak_bisa_menangkap_bidak_sendiri() -> void:
	_clear_and_place([
		{"pos": Vector2i(2, 2), "type": BoardScript.ROOK, "player": 1},
		{"pos": Vector2i(2, 1), "type": BoardScript.ROOK, "player": 1},
	])
	var moves: Array = board.get_moves(Vector2i(2, 2))
	assert_eq(moves.size(), 6)
	assert_true(_move_to(moves, Vector2i(2, 1)).is_empty())

	var result: Dictionary = board.try_move(Vector2i(2, 2), Vector2i(2, 1))
	assert_false(result["ok"])
	assert_eq(result["reason"], "Tidak ada langkah sah dari kotak itu")


func test_gerak_berubah_giliran() -> void:
	_clear_and_place([
		{"pos": Vector2i(0, 2), "type": BoardScript.PAWN, "player": 1},
	])
	var result: Dictionary = board.try_move(Vector2i(0, 2), Vector2i(0, 1))
	assert_true(result["ok"])
	assert_eq(board.current_player, 2)
	assert_eq(board.piece_at(Vector2i(0, 1))["type"], BoardScript.PAWN)
	assert_true(board.piece_at(Vector2i(0, 2)).is_empty())


func test_bukan_giliran_tidak_boleh_bergerak() -> void:
	_clear_and_place([
		{"pos": Vector2i(0, 2), "type": BoardScript.PAWN, "player": 2},
	])
	var result: Dictionary = board.try_move(Vector2i(0, 2), Vector2i(0, 1))
	assert_false(result["ok"])
	assert_eq(result["reason"], "Bukan giliran bidak itu")


func test_pion_jadi_ratu_di_baris_ujung() -> void:
	_clear_and_place([
		{"pos": Vector2i(0, 1), "type": BoardScript.PAWN, "player": 1},
	])
	var result: Dictionary = board.try_move(Vector2i(0, 1), Vector2i(0, 0))
	assert_true(result["ok"])
	assert_true(result["promotes"])
	assert_eq(board.piece_at(Vector2i(0, 0))["type"], BoardScript.QUEEN)


func test_pion_lawan_jadi_ratu_di_baris_ujung() -> void:
	_clear_and_place([
		{"pos": Vector2i(4, 3), "type": BoardScript.PAWN, "player": 2},
	])
	board.current_player = 2
	var result: Dictionary = board.try_move(Vector2i(4, 3), Vector2i(4, 4))
	assert_true(result["ok"])
	assert_eq(board.piece_at(Vector2i(4, 4))["type"], BoardScript.QUEEN)


func test_tidak_ada_langkah_sah_lalu_lewat() -> void:
	_clear_and_place([
		{"pos": Vector2i(0, 2), "type": BoardScript.PAWN, "player": 1},
		{"pos": Vector2i(0, 1), "type": BoardScript.PAWN, "player": 1},
		{"pos": Vector2i(0, 0), "type": BoardScript.PAWN, "player": 1},
	])
	assert_false(board.has_legal_moves(1))

	board.pass_turn()
	assert_eq(board.current_player, 2)
	assert_eq(board.moves_without_capture, 1)


func test_makan_menghitung_ulang_waktu() -> void:
	_clear_and_place([
		{"pos": Vector2i(0, 2), "type": BoardScript.ROOK, "player": 1},
		{"pos": Vector2i(0, 1), "type": BoardScript.PAWN, "player": 2},
	])
	board.moves_without_capture = 5
	var result: Dictionary = board.try_move(Vector2i(0, 2), Vector2i(0, 1))
	assert_true(result["ok"])
	assert_eq(result["captured"], BoardScript.PAWN)
	assert_eq(board.moves_without_capture, 0)


func test_menang_kalau_bidak_lawan_habis() -> void:
	_clear_and_place([
		{"pos": Vector2i(0, 2), "type": BoardScript.ROOK, "player": 1},
		{"pos": Vector2i(0, 1), "type": BoardScript.PAWN, "player": 2},
	])
	var result: Dictionary = board.try_move(Vector2i(0, 2), Vector2i(0, 1))
	assert_true(result["ok"])
	assert_eq(board.count_pieces(2), 0)
	assert_eq(board.winner(), 1)


func test_timeout_30_gerakan_dibanding_nilai_bidak() -> void:
	_clear_and_place([
		{"pos": Vector2i(0, 2), "type": BoardScript.ROOK, "player": 1},
		{"pos": Vector2i(4, 2), "type": BoardScript.PAWN, "player": 2},
	])
	board.moves_without_capture = 29

	var result: Dictionary = board.try_move(Vector2i(0, 2), Vector2i(0, 1))
	assert_true(result["ok"])
	assert_eq(board.moves_without_capture, 30)
	assert_eq(board.winner(), 1)


func test_timeout_sisa_sama_tarik() -> void:
	_clear_and_place([
		{"pos": Vector2i(0, 2), "type": BoardScript.ROOK, "player": 1},
		{"pos": Vector2i(4, 2), "type": BoardScript.ROOK, "player": 2},
	])
	board.moves_without_capture = 29
	board.try_move(Vector2i(0, 2), Vector2i(0, 1))
	assert_eq(board.moves_without_capture, 30)
	assert_eq(board.winner(), 0)