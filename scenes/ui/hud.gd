extends CanvasLayer


@onready var prompt: Label = $Prompt


func show_prompt(show: bool) -> void:
	prompt.visible = show
