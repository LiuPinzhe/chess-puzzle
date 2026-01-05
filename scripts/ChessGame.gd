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

func _ready():
	chess_board.game_over.connect(_on_game_over)
	chess_board.level_complete.connect(_on_level_complete)
	restart_button.pressed.connect(_on_restart_pressed)
	ai_toggle.toggled.connect(_on_ai_toggled)
	next_level_button.pressed.connect(_on_next_level_pressed)
	skip_level_button.pressed.connect(_on_skip_level_pressed)
	next_level_button.visible = false
	_update_level_label()
	chess_board.set_ai_enabled(true)

func _process(_delta):
	var player = "白方" if chess_board.current_player == ChessPiece.PieceColor.WHITE else "黑方"
	current_player_label.text = "当前玩家: " + player

func _on_game_over(winner: ChessPiece.PieceColor):
	var text = "白方获胜!" if winner == ChessPiece.PieceColor.WHITE else "黑方获胜!"
	game_status_label.text = text

func _on_restart_pressed():
	print("重新开始按钮被点击")
	chess_board.load_level(chess_board.current_level)
	game_status_label.text = "游戏进行中"
	next_level_button.visible = false
	_update_level_label()

func _on_ai_toggled(enabled: bool):
	chess_board.set_ai_enabled(enabled)

func _on_level_complete(level: int):
	game_status_label.text = "关卡完成！"
	if level < LevelConfig.get_total_levels():
		next_level_button.visible = true

func _on_next_level_pressed():
	chess_board.load_level(chess_board.current_level + 1)
	game_status_label.text = "游戏进行中"
	next_level_button.visible = false
	_update_level_label()

func _update_level_label():
	level_label.text = chess_board.get_level_name()

func _on_skip_level_pressed():
	chess_board.load_level(chess_board.current_level + 1)
	game_status_label.text = "游戏进行中"
	next_level_button.visible = false
	_update_level_label()
