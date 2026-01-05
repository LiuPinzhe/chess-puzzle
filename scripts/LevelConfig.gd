extends Node
class_name LevelConfig

static func get_level(level_num: int) -> Dictionary:
	match level_num:
		1:
			return {
				"name": "关卡1: 基础将杀",
				"white": [
					{"type": ChessPiece.PieceType.KING, "pos": Vector2i(4, 7)},
					{"type": ChessPiece.PieceType.ROOK, "pos": Vector2i(0, 7)},
					{"type": ChessPiece.PieceType.ROOK, "pos": Vector2i(7, 7)}
				],
				"black": [
					{"type": ChessPiece.PieceType.KING, "pos": Vector2i(4, 0)}
				]
			}
		2:
			return {
				"name": "关卡2: 如何算赢？",
				"white": [
					{"type": ChessPiece.PieceType.KING, "pos": Vector2i(4, 7)}
				],
				"black": [],
				"portal": Vector2i(4, 0),
				"no_ai": true
			}
		3:
			return {
				"name": "关卡3: 傀儡师",
				"white": [
					{"type": ChessPiece.PieceType.KING, "pos": Vector2i(4, 7)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(3, 6)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(5, 6)},
					{"type": ChessPiece.PieceType.KNIGHT, "pos": Vector2i(1, 7)}
				],
				"black": [
					{"type": ChessPiece.PieceType.KING, "pos": Vector2i(4, 0)},
					{"type": ChessPiece.PieceType.QUEEN, "pos": Vector2i(3, 3)},
					{"type": ChessPiece.PieceType.ROOK, "pos": Vector2i(7, 4)},
					{"type": ChessPiece.PieceType.ROOK, "pos": Vector2i(0, 4)},
					{"type": ChessPiece.PieceType.BISHOP, "pos": Vector2i(2, 2)},
					{"type": ChessPiece.PieceType.KNIGHT, "pos": Vector2i(5, 3)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(4, 5)}
				],
				"show_ai_toggle": true
			}
		4:
			return {
				"name": "关卡4: 神速力",
				"white": [
					{"type": ChessPiece.PieceType.KING, "pos": Vector2i(4, 7)},
					{"type": ChessPiece.PieceType.KNIGHT, "pos": Vector2i(2, 7)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(4, 6)}
				],
				"black": [
					{"type": ChessPiece.PieceType.KING, "pos": Vector2i(4, 0)},
					{"type": ChessPiece.PieceType.QUEEN, "pos": Vector2i(3, 2)},
					{"type": ChessPiece.PieceType.ROOK, "pos": Vector2i(7, 3)},
					{"type": ChessPiece.PieceType.BISHOP, "pos": Vector2i(5, 2)}
				],
				"double_move": true
			}
		5:
			return {
				"name": "关卡5: 失败是成功之母",
				"white": [
					{"type": ChessPiece.PieceType.KING, "pos": Vector2i(4, 7)}
				],
				"black": [
					{"type": ChessPiece.PieceType.KING, "pos": Vector2i(4, 0)},
					{"type": ChessPiece.PieceType.ROOK, "pos": Vector2i(0, 3)},
					{"type": ChessPiece.PieceType.ROOK, "pos": Vector2i(7, 3)},
					{"type": ChessPiece.PieceType.ROOK, "pos": Vector2i(3, 0)},
					{"type": ChessPiece.PieceType.ROOK, "pos": Vector2i(5, 0)}
				],
				"convert_on_loss": true
			}
		6:
			return {
				"name": "关卡6: 回合制？",
				"white": [
					{"type": ChessPiece.PieceType.ROOK, "pos": Vector2i(0, 7)},
					{"type": ChessPiece.PieceType.KNIGHT, "pos": Vector2i(1, 7)},
					{"type": ChessPiece.PieceType.BISHOP, "pos": Vector2i(2, 7)},
					{"type": ChessPiece.PieceType.QUEEN, "pos": Vector2i(3, 7)},
					{"type": ChessPiece.PieceType.KING, "pos": Vector2i(4, 7)},
					{"type": ChessPiece.PieceType.BISHOP, "pos": Vector2i(5, 7)},
					{"type": ChessPiece.PieceType.KNIGHT, "pos": Vector2i(6, 7)},
					{"type": ChessPiece.PieceType.ROOK, "pos": Vector2i(7, 7)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(0, 6)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(1, 6)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(2, 6)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(3, 6)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(4, 6)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(5, 6)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(6, 6)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(7, 6)}
				],
				"black": [
					{"type": ChessPiece.PieceType.ROOK, "pos": Vector2i(0, 0)},
					{"type": ChessPiece.PieceType.KNIGHT, "pos": Vector2i(1, 0)},
					{"type": ChessPiece.PieceType.BISHOP, "pos": Vector2i(2, 0)},
					{"type": ChessPiece.PieceType.QUEEN, "pos": Vector2i(3, 0)},
					{"type": ChessPiece.PieceType.KING, "pos": Vector2i(4, 0)},
					{"type": ChessPiece.PieceType.BISHOP, "pos": Vector2i(5, 0)},
					{"type": ChessPiece.PieceType.KNIGHT, "pos": Vector2i(6, 0)},
					{"type": ChessPiece.PieceType.ROOK, "pos": Vector2i(7, 0)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(0, 1)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(1, 1)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(2, 1)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(3, 1)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(4, 1)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(5, 1)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(6, 1)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(7, 1)}
				],
				"realtime_mode": true
			}
		7:
			return {
				"name": "关卡7: 佣兵骑士",
				"white": [
					{"type": ChessPiece.PieceType.KING, "pos": Vector2i(4, 7)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(2, 6)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(3, 6)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(4, 6)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(5, 6)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(6, 6)}
				],
				"black": [
					{"type": ChessPiece.PieceType.KING, "pos": Vector2i(4, 0)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(2, 1)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(3, 1)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(4, 1)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(5, 1)},
					{"type": ChessPiece.PieceType.PAWN, "pos": Vector2i(6, 1)}
				],
				"disguised_pawns": true
			}
		_:
			return get_level(2)

static func get_total_levels() -> int:
	return 11
