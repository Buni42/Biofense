extends VBoxContainer
## VISUALIZATION: blood currency bar.

func bind(level: LevelModel) -> void:
	level.blood_changed.connect(_on_blood_changed)
	_on_blood_changed(level.blood)

func _on_blood_changed(blood: float) -> void:
	$ProgressBar.value = blood
