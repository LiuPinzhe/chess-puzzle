extends Control
class_name ChessGame

@onready var chess_board = $ChessBoard
@onready var current_player_label = $UIPanel/CurrentPlayerLabel
@onready var game_status_label = $UIPanel/GameStatusLabel
@onready var restart_button = $UIPanel/RestartButton
@onready var ai_toggle = $UIPanel/AIToggle

func _ready():
	chess_board.game_over.connect(_on_game_over)
	restart_button.pressed.connect(_on_restart_pressed)
	ai_toggle.toggled.connect(_on_ai_toggled)

func _process(_delta):
	var player = "白方" if chess_board.current_player == ChessPiece.PieceColor.WHITE else "黑方"
	current_player_label.text = "当前玩家: " + player

func _on_game_over(winner: ChessPiece.PieceColor):
	var text = "白方获胜!" if winner == ChessPiece.PieceColor.WHITE else "黑方获胜!"
	game_status_label.text = text

func _on_restart_pressed():
	print("重新开始按钮被点击")
	get_tree().reload_current_scene()

func _on_ai_toggled(enabled: bool):
	chess_board.set_ai_enabled(enabled)
