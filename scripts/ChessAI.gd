extends Node
class_name ChessAI

const PIECE_VALUES = {
	ChessPiece.PieceType.PAWN: 100,
	ChessPiece.PieceType.KNIGHT: 320,
	ChessPiece.PieceType.BISHOP: 330,
	ChessPiece.PieceType.ROOK: 500,
	ChessPiece.PieceType.QUEEN: 900,
	ChessPiece.PieceType.KING: 20000
}

func get_best_move(board_state: Array, color: ChessPiece.PieceColor) -> Dictionary:
	var best_move = null
	var best_score = -INF
	
	for y in range(8):
		for x in range(8):
			var piece = board_state[y][x]
			if piece and piece.piece_color == color:
				var moves = piece.get_possible_moves(board_state)
				for move in moves:
					var score = _evaluate_move(board_state, piece, move, color)
					if score > best_score:
						best_score = score
						best_move = {"piece": piece, "to": move}
	
	return best_move

func _evaluate_move(board_state: Array, piece: ChessPiece, to: Vector2i, color: ChessPiece.PieceColor) -> float:
	var score = 0.0
	var target = board_state[to.y][to.x]
	
	if target:
		score += PIECE_VALUES[target.piece_type]
	
	score += randf() * 10
	
	return score
