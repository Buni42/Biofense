extends CanvasLayer
## VISUALIZATION: the fps / object counter. Shown when the options say so (OptionsModel.show_fps).

func _ready() -> void:
	GameData.options.changed.connect(_on_options_changed)

func _on_options_changed() -> void:
	$VBoxContainer.visible = GameData.options.show_fps

func _process(_delta):
	$VBoxContainer/FPS.text = "FPS: " + str(Performance.get_monitor(Performance.TIME_FPS))
	$VBoxContainer/RenderedObjects.text = "rendered objects: " + str(Performance.get_monitor(Performance.OBJECT_COUNT))
