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
var current_level = 1
var portal_position: Vector2i = Vector2i(-1, -1)
var portal_label: Label = null
var moves_remaining: int = 1
var is_game_over: bool = false
var has_converted: bool = false
var white_king_position: Vector2i = Vector2i(-1, -1)
var realtime_timer: Timer = null

signal game_over(winner: ChessPiece.PieceColor)
signal level_complete(level: int)
signal white_king_captured()

func _ready():
	custom_minimum_size = Vector2(512, 512)
	ai = ChessAI.new()
	load_level(current_level)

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
	var level_data = LevelConfig.get_level(current_level)
	
	if level_data.has("portal"):
		portal_position = level_data.portal
		_create_portal(portal_position)
	else:
		portal_position = Vector2i(-1, -1)
	
	for piece_data in level_data.white:
		_add_piece(piece_data.type, ChessPiece.PieceColor.WHITE, piece_data.pos)
		if piece_data.type == ChessPiece.PieceType.KING:
			white_king_position = piece_data.pos
	
	for piece_data in level_data.black:
		_add_piece(piece_data.type, ChessPiece.PieceColor.BLACK, piece_data.pos)

func _create_portal(pos: Vector2i):
	portal_label = Label.new()
	portal_label.text = "🌀"
	portal_label.position = Vector2(pos.x * SQUARE_SIZE, pos.y * SQUARE_SIZE)
	portal_label.size = Vector2(SQUARE_SIZE, SQUARE_SIZE)
	portal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	portal_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	portal_label.add_theme_font_size_override("font_size", 48)
	portal_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portal_label.z_index = 10
	add_child(portal_label)

func _add_piece(type: ChessPiece.PieceType, color: ChessPiece.PieceColor, pos: Vector2i):
	var piece = ChessPiece.new()
	var level_data = LevelConfig.get_level(current_level)
	var disguise = ChessPiece.PieceType.KNIGHT if level_data.get("disguised_pawns", false) and type == ChessPiece.PieceType.PAWN and color == ChessPiece.PieceColor.WHITE else -1
	piece.setup(type, color, pos, disguise)
	piece.position = Vector2(pos.x * SQUARE_SIZE, pos.y * SQUARE_SIZE)
	piece.z_index = 30  # 确保棋子在高亮之上
	piece.piece_clicked.connect(_on_piece_clicked)
	piece.piece_drag_started.connect(_on_piece_drag_started)
	piece.piece_drag_ended.connect(_on_piece_drag_ended)
	add_child(piece)
	board_state[pos.y][pos.x] = piece

func _on_piece_clicked(piece: ChessPiece):
	if is_ai_thinking or is_game_over:
		return
	
	var level_data = LevelConfig.get_level(current_level)
	
	# 如果已选中棋子，检查是否可以吃掉点击的棋子
	if selected_piece:
		var moves = selected_piece.get_possible_moves(board_state)
		if piece.board_position in moves:
			# 可以吃掉这个棋子
			_move_piece(selected_piece, piece.board_position)
			return
	
	# 检查是否可以选择这个棋子
	if not level_data.get("realtime_mode", false) and piece.piece_color != current_player:
		# 非实时模式下，不能选择对方棋子，但如果已选中己方棋子则上面已处理吃子
		return
	
	if level_data.get("realtime_mode", false) and piece.piece_color != ChessPiece.PieceColor.WHITE:
		# 实时模式下，只能选择白方棋子
		return
	
	print("棋盘接收到点击: ", piece.piece_type, " ", piece.piece_color)
	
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
	if is_ai_thinking or is_game_over:
		return
	
	var level_data = LevelConfig.get_level(current_level)
	if not level_data.get("realtime_mode", false) and piece.piece_color != current_player:
		return
	
	if level_data.get("realtime_mode", false) and piece.piece_color != ChessPiece.PieceColor.WHITE:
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
	if is_ai_thinking or is_game_over:
		piece.position = Vector2(piece.board_position.x * SQUARE_SIZE, piece.board_position.y * SQUARE_SIZE)
		return
	
	var level_data = LevelConfig.get_level(current_level)
	if not level_data.get("realtime_mode", false) and piece.piece_color != current_player:
		piece.position = Vector2(piece.board_position.x * SQUARE_SIZE, piece.board_position.y * SQUARE_SIZE)
		return
	
	if level_data.get("realtime_mode", false) and piece.piece_color != ChessPiece.PieceColor.WHITE:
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
					get_viewport().set_input_as_handled()
			else:
				_deselect()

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
		if target.piece_type == ChessPiece.PieceType.KING:
			var target_color = target.piece_color
			target.queue_free()
			board_state[from.y][from.x] = null
			board_state[to.y][to.x] = piece
			piece.board_position = to
			piece.position = Vector2(to.x * SQUARE_SIZE, to.y * SQUARE_SIZE)
			_deselect()
			
			await get_tree().create_timer(0.5).timeout
			
			if target_color == ChessPiece.PieceColor.BLACK:
				is_game_over = true
				level_complete.emit(current_level)
			else:
				is_game_over = true
				var level_data = LevelConfig.get_level(current_level)
				if level_data.get("convert_on_loss", false) and not has_converted:
					white_king_captured.emit()
					return
			game_over.emit(piece.piece_color)
			return
		else:
			target.queue_free()
	
	board_state[from.y][from.x] = null
	board_state[to.y][to.x] = piece
	piece.board_position = to
	piece.position = Vector2(to.x * SQUARE_SIZE, to.y * SQUARE_SIZE)
	
	if portal_position != Vector2i(-1, -1) and to == portal_position and piece.piece_type == ChessPiece.PieceType.KING:
		is_game_over = true
		level_complete.emit(current_level)
		game_over.emit(piece.piece_color)
		return
	
	moves_remaining -= 1
	if moves_remaining <= 0:
		var level_data = LevelConfig.get_level(current_level)
		if not level_data.get("realtime_mode", false):
			current_player = ChessPiece.PieceColor.BLACK if current_player == ChessPiece.PieceColor.WHITE else ChessPiece.PieceColor.WHITE
		moves_remaining = _get_moves_per_turn()
	_deselect()
	
	var level_data = LevelConfig.get_level(current_level)
	if level_data.get("realtime_mode", false):
		return
	if level_data.get("no_ai", false):
		if current_player == ChessPiece.PieceColor.BLACK:
			current_player = ChessPiece.PieceColor.WHITE
			moves_remaining = _get_moves_per_turn()
	elif ai_enabled and current_player == ChessPiece.PieceColor.BLACK and not is_ai_thinking:
		_ai_move()

func _ai_move():
	is_ai_thinking = true
	await get_tree().create_timer(0.5).timeout
	
	var move = ai.get_best_move(board_state, ChessPiece.PieceColor.BLACK)
	if move.has("piece") and move.has("to"):
		_move_piece(move.piece, move.to)
	
	is_ai_thinking = false

func set_ai_enabled(enabled: bool):
	ai_enabled = enabled
	if ai_enabled and current_player == ChessPiece.PieceColor.BLACK and not is_ai_thinking:
		_ai_move()

func load_level(level: int):
	current_level = level
	_clear_board()
	_init_board()
	_create_pieces()
	current_player = ChessPiece.PieceColor.WHITE
	moves_remaining = _get_moves_per_turn()
	is_game_over = false
	has_converted = false
	
	var level_data = LevelConfig.get_level(current_level)
	if level_data.get("realtime_mode", false):
		_start_realtime_mode()
	else:
		_stop_realtime_mode()
	
	queue_redraw()

func _clear_board():
	for y in range(8):
		for x in range(8):
			if board_state.size() > y and board_state[y].size() > x:
				var piece = board_state[y][x]
				if piece:
					piece.queue_free()
	
	board_state.clear()
	
	if portal_label:
		portal_label.queue_free()
		portal_label = null
	
	if selection_highlight:
		selection_highlight.queue_free()
		selection_highlight = null
	if last_move_from:
		last_move_from.queue_free()
		last_move_from = null
	if last_move_to:
		last_move_to.queue_free()
		last_move_to = null
	
	for h in highlights:
		h.queue_free()
	highlights.clear()
	
	selected_piece = null

func get_level_name() -> String:
	return LevelConfig.get_level(current_level).name

func _get_moves_per_turn() -> int:
	var level_data = LevelConfig.get_level(current_level)
	if level_data.get("double_move", false) and current_player == ChessPiece.PieceColor.WHITE:
		return 2
	return 1

func get_moves_remaining() -> int:
	return moves_remaining

func convert_black_to_white():
	has_converted = true
	is_game_over = false
	current_player = ChessPiece.PieceColor.WHITE
	moves_remaining = _get_moves_per_turn()
	
	for y in range(8):
		for x in range(8):
			var piece = board_state[y][x]
			if piece and piece.piece_color == ChessPiece.PieceColor.BLACK and piece.piece_type != ChessPiece.PieceType.KING:
				piece.piece_color = ChessPiece.PieceColor.WHITE
				piece.setup(piece.piece_type, ChessPiece.PieceColor.WHITE, piece.board_position)
	
	if white_king_position != Vector2i(-1, -1):
		_add_piece(ChessPiece.PieceType.KING, ChessPiece.PieceColor.WHITE, white_king_position)

func _start_realtime_mode():
	if not realtime_timer:
		realtime_timer = Timer.new()
		realtime_timer.wait_time = 5.0
		realtime_timer.timeout.connect(_on_realtime_timer)
		add_child(realtime_timer)
	realtime_timer.start()

func _stop_realtime_mode():
	if realtime_timer:
		realtime_timer.stop()

func _on_realtime_timer():
	if is_game_over or is_ai_thinking:
		return
	if ai_enabled:
		_ai_move()
