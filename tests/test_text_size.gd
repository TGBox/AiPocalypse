extends RefCounted

## Three sizes of letters, changed while everything is open.


func _size(label: Control) -> int:
	return label.get_theme_font_size("font_size")


func test_sentences_grow_more_than_captions() -> bool:
	TextSize.choose("huge")
	var grown: bool = TextSize.text(20) == 26 and TextSize.caption(20) == 23
	TextSize.choose("something else")
	var kept: bool = TextSize.step == "huge"
	TextSize.choose(TextSize.NORMAL)
	return grown and kept and TextSize.text(21) == 21 and TextSize.caption(21) == 21


func test_open_texts_change_and_come_back() -> bool:
	var column: VBoxContainer = UiKit.column()
	var words: Label = UiKit.wrapped("", 20)
	var fixed: Label = UiKit.label("", 20)
	column.add_child(words)
	column.add_child(fixed)
	UiKit.keep_size(fixed)
	TextSize.choose("huge")
	UiKit.resize_texts(column)
	var large: Array[int] = [_size(words), _size(fixed)]
	TextSize.choose(TextSize.NORMAL)
	UiKit.resize_texts(column)
	var back: int = _size(words)
	column.free()
	return large[0] == 26 and large[1] == 20 and back == 20


## The bar at the bottom has no room to grow, only its messages do.
func test_the_bar_keeps_its_shape() -> bool:
	var sizes: Array[Vector2] = []
	for step: String in TextSize.STEPS:
		TextSize.choose(step)
		var bar: InterfaceBar = InterfaceBar.new()
		sizes.append(Vector2(bar._monitor.size.y, _size(bar._hp)))
		bar.free()
	TextSize.choose(TextSize.NORMAL)
	return sizes.all(func(size: Vector2) -> bool: return size.x <= sizes[0].x and size.x > sizes[0].x * 0.7 and size.y == sizes[0].y)
