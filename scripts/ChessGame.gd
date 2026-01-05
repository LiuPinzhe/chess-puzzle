extends Control
class_name ChessGame

@onready var chess_board = $ChessBoard
@onready var current_player_label = $UIPanel/CurrentPlayerLabel
@onready var game_status_label = $UIPanel/GameStatusLabel
@onready var restart_button = $UIPanel/RestartButton
@onready var ai_toggle = $UIPanel/AIToggle
@onready var level_label = $UIPanel/LevelLabel
@onready var next_level_button = $UIPanel/NextLevelButton
@onready var skip_level_button = $UIPanel/SkipLevelButton

var convert_button: Button = null

func _ready():
	chess_board.game_over.connect(_on_game_over)
	chess_board.level_complete.connect(_on_level_complete)
	chess_board.white_king_captured.connect(_on_white_king_captured)
	restart_button.pressed.connect(_on_restart_pressed)
	ai_toggle.toggled.connect(_on_ai_toggled)
	next_level_button.pressed.connect(_on_next_level_pressed)
	skip_level_button.pressed.connect(_on_skip_level_pressed)
	next_level_button.visible = false
	_update_level_label()
	_update_ai_toggle_visibility()
	chess_board.set_ai_enabled(true)

func _process(_delta):
	var player = "白方" if chess_board.current_player == ChessPiece.PieceColor.WHITE else "黑方"
	var moves_text = ""
	var level_data = LevelConfig.get_level(chess_board.current_level)
	if level_data.get("double_move", false) and chess_board.current_player == ChessPiece.PieceColor.WHITE:
		moves_text = " (剩余移动: " + str(chess_board.get_moves_remaining()) + ")"
	current_player_label.text = "当前玩家: " + player + moves_text

func _on_game_over(winner: ChessPiece.PieceColor):
	var text = "白方获胜!" if winner == ChessPiece.PieceColor.WHITE else "黑方获胜!"
	game_status_label.text = text

func _on_restart_pressed():
	print("重新开始按钮被点击")
	_hide_convert_button()
	_reset_ai_for_level()
	chess_board.load_level(chess_board.current_level)
	game_status_label.text = "游戏进行中"
	next_level_button.visible = false
	_update_level_label()
	_update_ai_toggle_visibility()

func _on_ai_toggled(enabled: bool):
	chess_board.set_ai_enabled(enabled)

func _on_level_complete(level: int):
	game_status_label.text = "关卡完成！"
	if level < LevelConfig.get_total_levels():
		next_level_button.visible = true

func _on_next_level_pressed():
	_hide_convert_button()
	_reset_ai_for_level()
	chess_board.load_level(chess_board.current_level + 1)
	game_status_label.text = "游戏进行中"
	next_level_button.visible = false
	_update_level_label()
	_update_ai_toggle_visibility()

func _update_level_label():
	level_label.text = chess_board.get_level_name()

func _on_skip_level_pressed():
	_hide_convert_button()
	_reset_ai_for_level()
	chess_board.load_level(chess_board.current_level + 1)
	game_status_label.text = "游戏进行中"
	next_level_button.visible = false
	_update_level_label()
	_update_ai_toggle_visibility()

func _update_ai_toggle_visibility():
	var level_data = LevelConfig.get_level(chess_board.current_level)
	ai_toggle.visible = level_data.get("show_ai_toggle", false)

func _reset_ai_for_level():
	ai_toggle.set_pressed_no_signal(true)
	chess_board.set_ai_enabled(true)

func _on_white_king_captured():
	game_status_label.text = "白方失败..."
	_show_convert_button()

func _show_convert_button():
	if not convert_button:
		convert_button = Button.new()
		convert_button.text = "求求你了🥺"
		convert_button.pressed.connect(_on_convert_pressed)
		$UIPanel.add_child(convert_button)
	convert_button.visible = true

func _hide_convert_button():
	if convert_button:
		convert_button.visible = false

func _on_convert_pressed():
	game_status_label.text = "游戏进行中"
	_hide_convert_button()
	chess_board.convert_black_to_white()
