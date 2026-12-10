extends CanvasLayer

func _process(_delta):
	$VBoxContainer/FPS.text = "FPS: " + str(Performance.get_monitor(Performance.TIME_FPS))
	$VBoxContainer/RenderedObjects.text = "rendered objects: " + str(Performance.get_monitor(Performance.OBJECT_COUNT))                                             

