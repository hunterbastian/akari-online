extends SceneTree

## The title boots like the ship computer, then collapses like a CRT switching off.


func _init() -> void:
	var failed := await _run()
	if failed > 0:
		push_error("Title card tests failed (%d)." % failed)
		quit(1)
	else:
		print("Title card tests passed.")
		quit(0)


func _run() -> int:
	var failed := 0
	var card_script: Script = load("res://scripts/ui/title_card.gd")
	if card_script == null:
		push_error("title card script missing")
		return 1
	if card_script.WORD != "AKARI" or card_script.WORD_SUB != "ONLINE":
		push_error("title must read AKARI ONLINE")
		failed += 1
	var card = card_script.new()
	root.add_child(card)
	await process_frame
	card._apply(0.0)
	for label in card._boot:
		if label.visible_characters != 0:
			push_error("boot lines start blank")
			failed += 1
	if card._word.modulate.a > 0.0:
		push_error("wordmark waits for the boot lines")
		failed += 1
	card._apply(card.boot_done_at() + 2.0)
	for label in card._boot:
		if label.visible_characters != label.text.length():
			push_error("boot line not fully typed: %s" % label.text)
			failed += 1
	if card._word.modulate.a < 1.0 or card._prompt.modulate.a < 1.0:
		push_error("wordmark and prompt are lit after boot")
		failed += 1
	if card._frame.position.y + card._frame.size.y < card._prompt.position.y + card._prompt.size.y:
		push_error("prompt must sit inside the CRT frame")
		failed += 1
	card.set_dismiss(1.0)
	card._apply(card.boot_done_at() + 3.0)
	if card._screen.scale.y > 0.01 or card._screen.modulate.a > 0.01:
		push_error("dismiss collapses the screen to a line and fades it")
		failed += 1
	card.queue_free()
	return failed
