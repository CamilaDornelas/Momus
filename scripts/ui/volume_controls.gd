class_name VolumeControls
extends VBoxContainer
## Três barras de volume (Geral, Música, Efeitos). Usado no menu Opções e na pausa.
## Mouse: arraste. Teclado: ↑ ↓ escolhe a barra, ← → muda o volume.

const CHANNELS := [["geral", "Volume geral"], ["musica", "Música"], ["efeitos", "Efeitos sonoros"]]

var first_slider: HSlider


func _ready() -> void:
	add_theme_constant_override("separation", 2)
	for ch in CHANNELS:
		var label := Label.new()
		label.text = ch[1]
		label.add_theme_font_size_override("font_size", 11)
		add_child(label)
		var row := HBoxContainer.new()
		add_child(row)
		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.05
		slider.custom_minimum_size = Vector2(150, 14)
		slider.value = Audio.get_volume(ch[0])
		row.add_child(slider)
		var pct := Label.new()
		pct.custom_minimum_size = Vector2(34, 0)
		pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		pct.add_theme_font_size_override("font_size", 10)
		pct.text = "%d%%" % roundi(slider.value * 100)
		row.add_child(pct)
		var channel: String = ch[0]
		slider.value_changed.connect(func(v: float):
			Audio.set_volume(channel, v)
			pct.text = "%d%%" % roundi(v * 100)
			if channel != "musica":
				Audio.play_sfx("clique"))
		if first_slider == null:
			first_slider = slider


func refresh() -> void:
	var i := 0
	for c in get_children():
		if c is HBoxContainer:
			(c.get_child(0) as HSlider).set_value_no_signal(Audio.get_volume(CHANNELS[i][0]))
			(c.get_child(1) as Label).text = "%d%%" % roundi(Audio.get_volume(CHANNELS[i][0]) * 100)
			i += 1
