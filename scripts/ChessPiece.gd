extends Button
class_name ChessPiece

enum PieceType { PAWN, ROOK, KNIGHT, BISHOP, QUEEN, KING }
enum PieceColor { WHITE, BLACK }

var piece_type: PieceType
var piece_color: PieceColor
var board_position: Vector2i
var is_dragging = false
var original_position = Vector2.ZERO
var drag_start_pos = Vector2.ZERO
const DRAG_THRESHOLD = 5.0
var actual_type: PieceType

signal piece_clicked(piece: ChessPiece)
signal piece_drag_started(piece: ChessPiece)
signal piece_drag_ended(piece: ChessPiece, drop_pos: Vector2)

func _ready():
	custom_minimum_size = Vector2(64, 64)
	size = Vector2(64, 64)
	flat = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 30  # 提高棋子的基础z_index，确保在高亮之上

func _gui_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			drag_start_pos = get_global_mouse_position()
			original_position = position
			get_viewport().set_input_as_handled()
		else:
			var mouse_moved = get_global_mouse_position().distance_to(drag_start_pos)
			if is_dragging:
				is_dragging = false
				z_index = 30
				var drop_global_pos = get_global_mouse_position()
				piece_drag_ended.emit(self, drop_global_pos)
				get_viewport().set_input_as_handled()
			elif mouse_moved < DRAG_THRESHOLD:
				piece_clicked.emit(self)
				get_viewport().set_input_as_handled()
	
	if event is InputEventMouseMotion:
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			var mouse_moved = get_global_mouse_position().distance_to(drag_start_pos)
			if mouse_moved > DRAG_THRESHOLD and not is_dragging:
				is_dragging = true
				z_index = 100
				piece_drag_started.emit(self)
			if is_dragging:
				var mouse_pos = get_global_mouse_position()
				position = mouse_pos - get_parent().global_position - size / 2
				get_viewport().set_input_as_handled()

func setup(type: PieceType, color: PieceColor, pos: Vector2i, disguise: PieceType = -1):
	piece_type = type
	piece_color = color
	board_position = pos
	actual_type = type if disguise == -1 else disguise
	
	var sprite_index = {
		PieceType.PAWN: 0,
		PieceType.KNIGHT: 1,
		PieceType.ROOK: 2,
		PieceType.BISHOP: 3,
		PieceType.QUEEN: 4,
		PieceType.KING: 5
	}
	
	var color_folder = "WhitePieces" if color == PieceColor.WHITE else "BlackPieces"
	var texture_path = "res://assets/pieces/" + color_folder + ".png"
	
	var texture = load(texture_path)
	var atlas = AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(sprite_index[type] * 16, 0, 16, 16)
	
	icon = atlas
	expand_icon = true
	
	add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func set_selected(selected: bool):
	modulate = Color.YELLOW if selected else Color.WHITE

func get_possible_moves(board_state: Array) -> Array[Vector2i]:
	var moves: Array[Vector2i] = []
	var move_type = actual_type
	
	match move_type:
		PieceType.PAWN:
			var direction = -1 if piece_color == PieceColor.WHITE else 1
			var forward = Vector2i(board_position.x, board_position.y + direction)
			if _is_valid(forward) and board_state[forward.y][forward.x] == null:
				moves.append(forward)
				var start_row = 6 if piece_color == PieceColor.WHITE else 1
				if board_position.y == start_row:
					var forward2 = Vector2i(board_position.x, board_position.y + direction * 2)
					if _is_valid(forward2) and board_state[forward2.y][forward2.x] == null:
						moves.append(forward2)
			for dx in [-1, 1]:
				var capture_pos = Vector2i(board_position.x + dx, board_position.y + direction)
				if _is_valid(capture_pos):
					var target = board_state[capture_pos.y][capture_pos.x]
					if target != null and target.piece_color != piece_color:
						moves.append(capture_pos)
		
		PieceType.ROOK:
			for dir in [Vector2i(0,1), Vector2i(0,-1), Vector2i(1,0), Vector2i(-1,0)]:
				moves.append_array(_get_line_moves(board_state, dir))
		
		PieceType.KNIGHT:
			for offset in [Vector2i(2,1), Vector2i(2,-1), Vector2i(-2,1), Vector2i(-2,-1),
						   Vector2i(1,2), Vector2i(1,-2), Vector2i(-1,2), Vector2i(-1,-2)]:
				var pos = board_position + offset
				if _is_valid(pos):
					var target = board_state[pos.y][pos.x]
					if target == null or target.piece_color != piece_color:
						moves.append(pos)
		
		PieceType.BISHOP:
			for dir in [Vector2i(1,1), Vector2i(1,-1), Vector2i(-1,1), Vector2i(-1,-1)]:
				moves.append_array(_get_line_moves(board_state, dir))
		
		PieceType.QUEEN:
			for dir in [Vector2i(0,1), Vector2i(0,-1), Vector2i(1,0), Vector2i(-1,0),
						Vector2i(1,1), Vector2i(1,-1), Vector2i(-1,1), Vector2i(-1,-1)]:
				moves.append_array(_get_line_moves(board_state, dir))
		
		PieceType.KING:
			for dir in [Vector2i(0,1), Vector2i(0,-1), Vector2i(1,0), Vector2i(-1,0),
						Vector2i(1,1), Vector2i(1,-1), Vector2i(-1,1), Vector2i(-1,-1)]:
				var pos = board_position + dir
				if _is_valid(pos):
					var target = board_state[pos.y][pos.x]
					if target == null or target.piece_color != piece_color:
						moves.append(pos)
	
	return moves

func _get_line_moves(board_state: Array, direction: Vector2i) -> Array[Vector2i]:
	var moves: Array[Vector2i] = []
	for i in range(1, 8):
		var pos = board_position + direction * i
		if not _is_valid(pos):
			break
		var target = board_state[pos.y][pos.x]
		if target == null:
			moves.append(pos)
		elif target.piece_color != piece_color:
			moves.append(pos)
			break
		else:
			break
	return moves

func _is_valid(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.x < 8 and pos.y >= 0 and pos.y < 8
