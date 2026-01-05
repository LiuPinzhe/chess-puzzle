extends Control
class_name ChessBoard

const SQUARE_SIZE = 64

var board_state: Array = []
var selected_piece: ChessPiece = null
var current_player: ChessPiece.PieceColor = ChessPiece.PieceColor.WHITE
var highlights: Array[ColorRect] = []
var selection_highlight: ColorRect = null
var last_move_from: ColorRect = null
var last_move_to: ColorRect = null
var ai_enabled = false
var ai: ChessAI = null
var is_ai_thinking = false

signal game_over(winner: ChessPiece.PieceColor)

func _ready():
	custom_minimum_size = Vector2(512, 512)
	ai = ChessAI.new()
	_init_board()
	_create_pieces()

func _draw():
	for y in range(8):
		for x in range(8):
			var color = Color(0.93, 0.93, 0.82) if (x + y) % 2 == 0 else Color(0.45, 0.59, 0.34)
			draw_rect(Rect2(x * SQUARE_SIZE, y * SQUARE_SIZE, SQUARE_SIZE, SQUARE_SIZE), color)

func _init_board():
	for y in range(8):
		var row = []
		for x in range(8):
			row.append(null)
		board_state.append(row)

func _create_pieces():
	var piece_scene = preload("res://scripts/ChessPiece.gd")
	
	# 黑方
	_add_piece(ChessPiece.PieceType.ROOK, ChessPiece.PieceColor.BLACK, Vector2i(0, 0))
	_add_piece(ChessPiece.PieceType.KNIGHT, ChessPiece.PieceColor.BLACK, Vector2i(1, 0))
	_add_piece(ChessPiece.PieceType.BISHOP, ChessPiece.PieceColor.BLACK, Vector2i(2, 0))
	_add_piece(ChessPiece.PieceType.QUEEN, ChessPiece.PieceColor.BLACK, Vector2i(3, 0))
	_add_piece(ChessPiece.PieceType.KING, ChessPiece.PieceColor.BLACK, Vector2i(4, 0))
	_add_piece(ChessPiece.PieceType.BISHOP, ChessPiece.PieceColor.BLACK, Vector2i(5, 0))
	_add_piece(ChessPiece.PieceType.KNIGHT, ChessPiece.PieceColor.BLACK, Vector2i(6, 0))
	_add_piece(ChessPiece.PieceType.ROOK, ChessPiece.PieceColor.BLACK, Vector2i(7, 0))
	for x in range(8):
		_add_piece(ChessPiece.PieceType.PAWN, ChessPiece.PieceColor.BLACK, Vector2i(x, 1))
	
	# 白方
	for x in range(8):
		_add_piece(ChessPiece.PieceType.PAWN, ChessPiece.PieceColor.WHITE, Vector2i(x, 6))
	_add_piece(ChessPiece.PieceType.ROOK, ChessPiece.PieceColor.WHITE, Vector2i(0, 7))
	_add_piece(ChessPiece.PieceType.KNIGHT, ChessPiece.PieceColor.WHITE, Vector2i(1, 7))
	_add_piece(ChessPiece.PieceType.BISHOP, ChessPiece.PieceColor.WHITE, Vector2i(2, 7))
	_add_piece(ChessPiece.PieceType.QUEEN, ChessPiece.PieceColor.WHITE, Vector2i(3, 7))
	_add_piece(ChessPiece.PieceType.KING, ChessPiece.PieceColor.WHITE, Vector2i(4, 7))
	_add_piece(ChessPiece.PieceType.BISHOP, ChessPiece.PieceColor.WHITE, Vector2i(5, 7))
	_add_piece(ChessPiece.PieceType.KNIGHT, ChessPiece.PieceColor.WHITE, Vector2i(6, 7))
	_add_piece(ChessPiece.PieceType.ROOK, ChessPiece.PieceColor.WHITE, Vector2i(7, 7))

func _add_piece(type: ChessPiece.PieceType, color: ChessPiece.PieceColor, pos: Vector2i):
	var piece = ChessPiece.new()
	piece.setup(type, color, pos)
	piece.position = Vector2(pos.x * SQUARE_SIZE, pos.y * SQUARE_SIZE)
	piece.z_index = 20
	piece.piece_clicked.connect(_on_piece_clicked)
	piece.piece_drag_started.connect(_on_piece_drag_started)
	piece.piece_drag_ended.connect(_on_piece_drag_ended)
	add_child(piece)
	board_state[pos.y][pos.x] = piece

func _on_piece_clicked(piece: ChessPiece):
	if is_ai_thinking:
		return
	
	print("棋盘接收到点击: ", piece.piece_type, " ", piece.piece_color)
	
	if selected_piece:
		var moves = selected_piece.get_possible_moves(board_state)
		if piece.board_position in moves:
			_move_piece(selected_piece, piece.board_position)
			return
	
	if piece.piece_color != current_player:
		return
	
	if selected_piece == piece:
		_deselect()
		return
	
	_select(piece)

func _select(piece: ChessPiece):
	if selected_piece:
		selected_piece.set_selected(false)
	
	selected_piece = piece
	
	_clear_highlights()
	
	if selection_highlight:
		selection_highlight.queue_free()
	selection_highlight = ColorRect.new()
	selection_highlight.position = Vector2(piece.board_position.x * SQUARE_SIZE, piece.board_position.y * SQUARE_SIZE)
	selection_highlight.size = Vector2(SQUARE_SIZE, SQUARE_SIZE)
	selection_highlight.color = Color(0.81, 0.81, 0.44)
	selection_highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	selection_highlight.z_index = 5
	add_child(selection_highlight)
	
	var moves = piece.get_possible_moves(board_state)
	for move in moves:
		var highlight = ColorRect.new()
		highlight.position = Vector2(move.x * SQUARE_SIZE, move.y * SQUARE_SIZE)
		highlight.size = Vector2(SQUARE_SIZE, SQUARE_SIZE)
		highlight.color = Color(0, 1, 0, 0.3)
		highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
		highlight.z_index = 5
		add_child(highlight)
		highlights.append(highlight)

func _deselect():
	if selected_piece:
		selected_piece = null
	if selection_highlight:
		selection_highlight.queue_free()
		selection_highlight = null
	_clear_highlights()

func _clear_highlights():
	for h in highlights:
		h.queue_free()
	highlights.clear()

func _on_piece_drag_started(piece: ChessPiece):
	if is_ai_thinking:
		return
	
	if piece.piece_color != current_player:
		return
	
	if selected_piece and selected_piece != piece:
		pass
	
	selected_piece = piece
	
	_clear_highlights()
	
	if selection_highlight:
		selection_highlight.queue_free()
	selection_highlight = ColorRect.new()
	selection_highlight.position = Vector2(piece.board_position.x * SQUARE_SIZE, piece.board_position.y * SQUARE_SIZE)
	selection_highlight.size = Vector2(SQUARE_SIZE, SQUARE_SIZE)
	selection_highlight.color = Color(0.81, 0.81, 0.44)
	selection_highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	selection_highlight.z_index = 5
	add_child(selection_highlight)
	
	var moves = piece.get_possible_moves(board_state)
	for move in moves:
		var highlight = ColorRect.new()
		highlight.position = Vector2(move.x * SQUARE_SIZE, move.y * SQUARE_SIZE)
		highlight.size = Vector2(SQUARE_SIZE, SQUARE_SIZE)
		highlight.color = Color(0, 1, 0, 0.3)
		highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
		highlight.z_index = 5
		add_child(highlight)
		highlights.append(highlight)

func _on_piece_drag_ended(piece: ChessPiece, drop_pos: Vector2):
	if is_ai_thinking:
		piece.position = Vector2(piece.board_position.x * SQUARE_SIZE, piece.board_position.y * SQUARE_SIZE)
		return
	
	if piece.piece_color != current_player:
		piece.position = Vector2(piece.board_position.x * SQUARE_SIZE, piece.board_position.y * SQUARE_SIZE)
		return
	
	var local_pos = drop_pos - global_position
	var board_pos = Vector2i(int(local_pos.x / SQUARE_SIZE), int(local_pos.y / SQUARE_SIZE))
	
	if board_pos.x >= 0 and board_pos.x < 8 and board_pos.y >= 0 and board_pos.y < 8:
		var moves = piece.get_possible_moves(board_state)
		if board_pos in moves:
			_move_piece(piece, board_pos)
			return
	
	piece.position = Vector2(piece.board_position.x * SQUARE_SIZE, piece.board_position.y * SQUARE_SIZE)

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if selected_piece:
			var pos = Vector2i(int(event.position.x / SQUARE_SIZE), int(event.position.y / SQUARE_SIZE))
			if pos.x >= 0 and pos.x < 8 and pos.y >= 0 and pos.y < 8:
				var moves = selected_piece.get_possible_moves(board_state)
				if pos in moves:
					_move_piece(selected_piece, pos)

func _move_piece(piece: ChessPiece, to: Vector2i):
	var from = piece.board_position
	
	if last_move_from:
		last_move_from.queue_free()
	if last_move_to:
		last_move_to.queue_free()
	
	last_move_from = ColorRect.new()
	last_move_from.position = Vector2(from.x * SQUARE_SIZE, from.y * SQUARE_SIZE)
	last_move_from.size = Vector2(SQUARE_SIZE, SQUARE_SIZE)
	last_move_from.color = Color(0.67, 0.71, 0.38)
	last_move_from.mouse_filter = Control.MOUSE_FILTER_IGNORE
	last_move_from.z_index = 5
	add_child(last_move_from)
	
	last_move_to = ColorRect.new()
	last_move_to.position = Vector2(to.x * SQUARE_SIZE, to.y * SQUARE_SIZE)
	last_move_to.size = Vector2(SQUARE_SIZE, SQUARE_SIZE)
	last_move_to.color = Color(0.67, 0.71, 0.38)
	last_move_to.mouse_filter = Control.MOUSE_FILTER_IGNORE
	last_move_to.z_index = 5
	add_child(last_move_to)
	
	var target = board_state[to.y][to.x]
	if target:
		target.queue_free()
		if target.piece_type == ChessPiece.PieceType.KING:
			game_over.emit(piece.piece_color)
	
	board_state[from.y][from.x] = null
	board_state[to.y][to.x] = piece
	piece.board_position = to
	piece.position = Vector2(to.x * SQUARE_SIZE, to.y * SQUARE_SIZE)
	
	current_player = ChessPiece.PieceColor.BLACK if current_player == ChessPiece.PieceColor.WHITE else ChessPiece.PieceColor.WHITE
	_deselect()
	
	if ai_enabled and current_player == ChessPiece.PieceColor.BLACK and not is_ai_thinking:
		_ai_move()

func _ai_move():
	is_ai_thinking = true
	await get_tree().create_timer(0.5).timeout
	
	var move = ai.get_best_move(board_state, ChessPiece.PieceColor.BLACK)
	if move:
		_move_piece(move.piece, move.to)
	
	is_ai_thinking = false

func set_ai_enabled(enabled: bool):
	ai_enabled = enabled
	if ai_enabled and current_player == ChessPiece.PieceColor.BLACK and not is_ai_thinking:
		_ai_move()
