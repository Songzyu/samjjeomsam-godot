extends Node2D

const TITLES = ["원 멈추기", "숫자 카드", "풍선과 폭탄", "같은 단어", "컵 섞기",
	"불빛 순서", "다른 색", "가위바위보", "숫자 짝", "2.026초"]
const RULES = ["움직이는 원이 빈 원 안에 들어가면 정지 버튼을 누르세요.",
	"1부터 9까지 작은 수부터 차례대로 누르세요.",
	"풍선 10개를 터뜨리고 끝까지 폭탄을 피하세요.  ← →  또는  A / D 로 이동",
	"위에 제시된 단어와 똑같은 단어를 고르세요.",
	"별이 든 컵을 기억하고, 섞기가 끝나면 그 컵을 고르세요.",
	"불이 들어온 순서를 기억하고 그대로 누르세요.",
	"아홉 칸 중 색이 다른 하나를 고르세요.",
	"상대가 낸 손을 이기는 손을 고르세요.",
	"같은 숫자가 적힌 카드 두 장을 고르세요.",
	"시작 후 정확히 2.026초에 정지하세요.  스페이스바도 사용할 수 있습니다."]
const LIMITS = [8.0, 12.0, 16.0, 8.0, 18.0, 12.0, 7.0, 4.0, 10.0, 10.0]
const INK = Color("#f2f5ff")
const MUTED = Color("#a9b8d4")
const PANEL = Color("#17233c")
const BLUE = Color("#344c80")
const MINT = Color("#70efd2")
const PINK = Color("#fc7893")
const HANDS = ["가위", "바위", "보"]
const WORD_SETS = [
	["삼쩜삼", "삼점삼", "삼쩜상", "삼점상", "상쩜삼", "상점삼", "삼쩜삽", "삼쩜쌈", "삼찜삼"],
	["반짝반짝", "반짝반작", "반작반짝", "반짝반쨕", "반짝빤짝", "반짱반짝", "반짝반짱", "반쨕반짝", "빤짝반짝"],
	["보송보송", "보송보숭", "보숭보송", "보송보솜", "보솜보송", "보송포송", "포송보송", "보송보쏭", "보쏭보송"]
]

var order: Array[int] = []
var round_index := 0
var game := -1
var score := 0
var outcomes: Array[bool] = []
var active := false
var started := 0
var elapsed := 0.0
var arena: Control
var hud: Label
var timer_bar: ProgressBar
var title: Label
var rule: Label
var prompt: Label
var cards: Array[Button] = []
var sequence: Array[int] = []
var progress := 0
var answer := 0
var selection := -1
var ring_x := 0.0
var play_x := 480.0
var balloons: Array[Vector2] = []
var bombs: Array[Vector2] = []
var popped: Array[bool] = []
var cup_positions: Array[float] = []
var cup_swaps: Array[Vector2i] = []
var stopwatch_start := -1
var stopwatch_button: Button

func _ready() -> void:
	Input.use_accumulated_input = false
	hud = label("", Rect2(56, 23, 848, 32), 18, MINT)
	timer_bar = ProgressBar.new()
	timer_bar.position = Vector2(56, 66)
	timer_bar.size = Vector2(848, 7)
	timer_bar.max_value = 1.0
	timer_bar.show_percentage = false
	timer_bar.add_theme_stylebox_override("background", style(PANEL, 4))
	timer_bar.add_theme_stylebox_override("fill", style(MINT, 4))
	add_child(timer_bar)
	title = label("", Rect2(56, 94, 848, 66), 48, INK)
	rule = label("", Rect2(56, 164, 848, 56), 19, MUTED)
	show_home()

func style(color: Color, radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(radius)
	return box

func label(value: String, rect: Rect2, font_size: int, color: Color, parent: Node = self) -> Label:
	var item := Label.new()
	item.text = value
	item.position = rect.position
	item.size = rect.size
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.add_theme_font_size_override("font_size", font_size)
	item.add_theme_color_override("font_color", color)
	parent.add_child(item)
	return item

func button(value: String, rect: Rect2, action: Callable) -> Button:
	var item := Button.new()
	item.text = value
	item.position = rect.position
	item.size = rect.size
	item.focus_mode = Control.FOCUS_NONE
	item.add_theme_font_size_override("font_size", 26)
	paint_button(item, BLUE)
	item.pressed.connect(action)
	arena.add_child(item)
	return item

func paint_button(item: Button, color: Color) -> void:
	item.add_theme_stylebox_override("normal", style(color, 16))
	item.add_theme_stylebox_override("hover", style(color.lightened(0.12), 16))
	item.add_theme_stylebox_override("pressed", style(color.darkened(0.12), 16))
	item.add_theme_stylebox_override("disabled", style(color.darkened(0.28), 16))

func clear_arena() -> void:
	if is_instance_valid(arena):
		remove_child(arena)
		arena.queue_free()
	arena = Control.new()
	arena.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(arena)
	cards.clear()
	queue_redraw()

func show_home() -> void:
	clear_arena()
	hud.text = "미니게임 · 10 라운드"
	timer_bar.value = 1.0
	title.text = "삼쩜삼"
	rule.text = "무작위로 등장하는 열 가지 도전에서 점수를 모으세요."
	label("성공하면 1점 · 최고 10점", Rect2(56, 290, 848, 48), 30, INK, arena)
	button("게임 시작", Rect2(350, 407, 260, 68), begin_session)

func begin_session() -> void:
	order.assign(range(TITLES.size()))
	order.shuffle()
	outcomes.clear()
	round_index = 0
	score = 0
	begin_round()

func begin_round() -> void:
	clear_arena()
	game = order[round_index]
	title.text = TITLES[game]
	rule.text = RULES[game]
	progress = 0
	selection = -1
	elapsed = 0.0
	active = true
	started = Time.get_ticks_usec()
	prompt = label("", Rect2(56, 231, 848, 53), 27, MINT, arena)
	match game:
		0:
			answer = randi_range(205, 755)
			button("정지", Rect2(360, 480, 240, 68), stop_ring)
		1:
			var numbers := range(1, 10)
			numbers.shuffle()
			make_grid(numbers)
			prompt.text = "다음 숫자  1"
		2:
			setup_balloons()
		3:
			var words: Array = WORD_SETS.pick_random().duplicate()
			var target: String = words[0]
			words.shuffle()
			answer = words.find(target)
			make_grid(words)
			prompt.text = target
		4:
			setup_cups()
		5:
			sequence.assign(range(9))
			sequence.shuffle()
			sequence.resize(5)
			make_grid(["", "", "", "", "", "", "", "", ""])
		6:
			answer = randi_range(0, 8)
			make_grid(["", "", "", "", "", "", "", "", ""])
			var color := Color.from_hsv(randf(), 0.63, 0.78)
			for i in cards.size():
				paint_button(cards[i], color.lightened(0.16) if i == answer else color)
		7:
			answer = randi_range(0, 2)
			prompt.text = "상대  " + HANDS[answer]
			for i in 3:
				button(HANDS[i], Rect2(200 + 195 * i, 353, 170, 114), choose_hand.bind(i))
		8:
			var numbers := range(1, 101)
			numbers.shuffle()
			numbers.resize(8)
			numbers.append(numbers[0])
			numbers.shuffle()
			make_grid(numbers)
		9:
			stopwatch_start = -1
			prompt.text = "0.000"
			stopwatch_button = button("시작", Rect2(350, 402, 260, 74), stopwatch_action)
	refresh_hud(LIMITS[game])

func make_grid(values: Array) -> void:
	for i in values.size():
		var rect := Rect2(201 + (i % 3) * 190, 302 + floori(i / 3.0) * 91, 178, 79)
		cards.append(button(str(values[i]), rect, choose_card.bind(i)))

func choose_card(index: int) -> void:
	if not can_act():
		return
	match game:
		1:
			if cards[index].text.to_int() != progress + 1:
				finish(false, "숫자 순서가 달라요")
				return
			progress += 1
			cards[index].disabled = true
			if progress == 9:
				finish(true)
			else:
				prompt.text = "다음 숫자  %d" % (progress + 1)
		3, 6:
			finish(index == answer)
		5:
			if round_time() < 4.0:
				return
			if sequence[progress] != index:
				finish(false, "불빛 순서가 달라요")
				return
			progress += 1
			if progress == sequence.size():
				finish(true)
		8:
			if selection == index:
				return
			if selection < 0:
				selection = index
				paint_button(cards[index], Color("#5364b6"))
			else:
				finish(cards[index].text == cards[selection].text)

func choose_hand(hand: int) -> void:
	if can_act():
		finish(hand == (answer + 1) % 3, "상대는 %s, 나는 %s" % [HANDS[answer], HANDS[hand]])

func round_time() -> float:
	return (Time.get_ticks_usec() - started) / 1000000.0

func can_act() -> bool:
	return active and round_time() < LIMITS[game]

func refresh_hud(limit: float) -> void:
	var remaining := maxf(0, limit - elapsed)
	hud.text = "라운드 %02d / 10                 점수 %d                 남은 시간 %.1f초" % [
		round_index + 1, score, remaining]
	timer_bar.value = remaining / limit

func _process(delta: float) -> void:
	if not active:
		return
	elapsed = round_time()
	var limit: float = LIMITS[game]
	refresh_hud(limit)
	match game:
		0:
			ring_x = moving_ring_x(elapsed)
			queue_redraw()
		2:
			update_balloons(delta)
		4:
			update_cups()
		5:
			update_lights()
		9:
			if stopwatch_start >= 0:
				prompt.text = format_ms(stopwatch_ms())
	if active and elapsed >= limit:
		if game == 2 and progress == 10:
			finish(true)
		else:
			finish(false, "시간 초과")

func moving_ring_x(seconds: float) -> float:
	return 120.0 + pingpong(seconds * 305.0, 720.0)

func stop_ring() -> void:
	if can_act():
		finish(absf(moving_ring_x(round_time()) - answer) <= 18.0)

func setup_balloons() -> void:
	play_x = 480.0
	balloons.clear()
	bombs.clear()
	popped.clear()
	for i in 10:
		balloons.append(Vector2(randf_range(120, 840), 0.4 + i * 0.92))
		popped.append(false)
	for i in 15:
		bombs.append(Vector2(randf_range(85, 875), 0.8 + i * 0.83))
	prompt.text = "풍선  0 / 10"

func balloon_position(data: Vector2, seconds: float) -> Vector2:
	return Vector2(data.x, 570.0 - (seconds - data.y) * 78.0)

func bomb_position(data: Vector2, seconds: float) -> Vector2:
	return Vector2(data.x, 307.0 + (seconds - data.y) * 156.0)

func update_balloons(delta: float) -> void:
	var axis := Input.get_axis("ui_left", "ui_right")
	axis += float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	play_x = clampf(play_x + clampf(axis, -1, 1) * 420.0 * delta, 82, 878)
	for bomb in bombs:
		if elapsed >= bomb.y and bomb_position(bomb, elapsed).distance_to(Vector2(play_x, 592)) < 29:
			finish(false, "폭탄에 닿았어요")
			return
	for i in balloons.size():
		if not popped[i] and balloon_position(balloons[i], elapsed).y < 307:
			finish(false, "풍선이 화면을 벗어났어요")
			return
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not can_act():
		return
	if game == 9 and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		stopwatch_action()
		get_viewport().set_input_as_handled()
	if game != 2 or not event is InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var seconds := round_time()
	for i in range(balloons.size() - 1, -1, -1):
		if not popped[i] and seconds >= balloons[i].y:
			var point := balloon_position(balloons[i], seconds)
			if point.y >= 307 and event.position.distance_to(point) <= 23:
				popped[i] = true
				progress += 1
				prompt.text = "풍선  %d / 10" % progress if progress < 10 else "풍선 완료 · 마지막까지 폭탄을 피하세요"
				return

func setup_cups() -> void:
	answer = randi_range(0, 2)
	cup_swaps.clear()
	for i in 10:
		var left := randi_range(0, 1)
		cup_swaps.append(Vector2i(left, left + 1))
	for i in 3:
		var cup := button("", Rect2(0, 395, 132, 126), choose_cup.bind(i))
		cup.flat = true
		cup.draw.connect(draw_cup.bind(cup, i))
		cards.append(cup)
	update_cups()

func draw_cup(cup: Button, index: int) -> void:
	var color := Color("#a79cf1") if cup.is_hovered() and elapsed >= 12.0 else Color("#8272d8")
	var body := PackedVector2Array([Vector2(28, 12), Vector2(104, 12),
		Vector2(128, 112), Vector2(4, 112)])
	cup.draw_colored_polygon(body, color)
	cup.draw_line(Vector2(4, 112), Vector2(128, 112), Color("#d0c7ff"), 5, true)
	if elapsed < 2.0 and index == answer:
		var star := PackedVector2Array()
		for i in 10:
			var radius := 28.0 if i % 2 == 0 else 12.0
			star.append(Vector2(66, 66) + Vector2.from_angle(i * TAU / 10 - PI / 2) * radius)
		cup.draw_colored_polygon(star, Color("#ffcf70"))

func update_cups() -> void:
	var shuffle_time := clampf(elapsed - 2.0, 0, 10)
	cup_positions.assign([230.0, 414.0, 598.0])
	var slots := [0, 1, 2]
	for i in floori(shuffle_time):
		var swap := cup_swaps[i]
		var first: int = slots[swap.x]
		slots[swap.x] = slots[swap.y]
		slots[swap.y] = first
	for slot in 3:
		cards[slots[slot]].position = Vector2(cup_positions[slot], 395)
	if elapsed >= 2.0 and elapsed < 12.0:
		var swap := cup_swaps[floori(shuffle_time)]
		var fraction := smoothstep(0, 1, fposmod(shuffle_time, 1.0))
		var arc := sin(fraction * PI) * 52.0
		cards[slots[swap.x]].position = Vector2(lerpf(cup_positions[swap.x], cup_positions[swap.y], fraction), 395 - arc)
		cards[slots[swap.y]].position = Vector2(lerpf(cup_positions[swap.y], cup_positions[swap.x], fraction), 395 + arc)
	for i in cards.size():
		cards[i].mouse_filter = Control.MOUSE_FILTER_STOP if elapsed >= 12.0 else Control.MOUSE_FILTER_IGNORE
		cards[i].queue_redraw()
	if elapsed < 2.0:
		prompt.text = "별이 들어 있는 컵을 기억하세요"
	elif elapsed < 12.0:
		prompt.text = "컵을 섞는 중  %.1f초" % (12.0 - elapsed)
	else:
		prompt.text = "별이 들어 있는 컵을 고르세요"

func choose_cup(index: int) -> void:
	if can_act() and round_time() >= 12.0:
		finish(index == answer)

func update_lights() -> void:
	var lit := -1
	if elapsed < 4.0:
		prompt.text = "불빛 순서를 기억하세요"
		if elapsed >= 0.5:
			var step := (elapsed - 0.5) / 0.7
			if floori(step) < sequence.size() and fposmod(step, 1.0) < 0.72:
				lit = sequence[floori(step)]
	else:
		prompt.text = "같은 순서로 누르세요  %d / %d" % [progress, sequence.size()]
	for i in cards.size():
		var symbol := "●" if i == lit else ""
		if cards[i].text != symbol:
			cards[i].text = symbol
			paint_button(cards[i], Color("#278777") if i == lit else BLUE)

func stopwatch_action() -> void:
	if not can_act():
		return
	if stopwatch_start < 0:
		stopwatch_start = Time.get_ticks_usec()
		stopwatch_button.text = "정지"
	else:
		var result := stopwatch_ms()
		finish(result == 2026, "기록  %s초" % format_ms(result))

func stopwatch_ms() -> int:
	return floori((Time.get_ticks_usec() - stopwatch_start) / 1000.0)

func format_ms(milliseconds: int) -> String:
	return "%d.%03d" % [floori(milliseconds / 1000.0), milliseconds % 1000]

func finish(success: bool, detail: String = "") -> void:
	if not active:
		return
	active = false
	outcomes.append(success)
	if success:
		score += 1
	clear_arena()
	hud.text = "라운드 %02d / 10                 점수 %d" % [round_index + 1, score]
	label("성공  +1점" if success else "실패  +0점", Rect2(56, 276, 848, 100), 49, MINT if success else PINK, arena)
	if not detail.is_empty():
		label(detail, Rect2(56, 380, 848, 40), 24, INK, arena)
	await get_tree().create_timer(1.35).timeout
	round_index += 1
	if round_index < order.size():
		begin_round()
	else:
		show_summary()

func show_summary() -> void:
	clear_arena()
	timer_bar.value = 1.0
	hud.text = "10 라운드 완료"
	title.text = "최종 점수  %d / 10" % score
	rule.text = "이번 판의 도전 결과"
	for i in outcomes.size():
		var x := 135.0 + 365 * (i % 2)
		var y := 246.0 + 52 * floori(i / 2.0)
		var result := "성공" if outcomes[i] else "실패"
		label("%s   ·   %s" % [TITLES[order[i]], result],
			Rect2(x, y, 330, 40), 21, MINT if outcomes[i] else MUTED, arena)
	button("다시 시작", Rect2(350, 553, 260, 68), begin_session)

func _draw() -> void:
	draw_style_box(style(PANEL, 26), Rect2(36, 224, 888, 420))
	if not active:
		return
	if game == 0:
		draw_line(Vector2(120, 369), Vector2(840, 369), BLUE, 4, true)
		draw_arc(Vector2(answer, 369), 42, 0, TAU, 64, MINT, 4, true)
		draw_circle(Vector2(ring_x, 369), 24, INK, true, -1.0, true)
	elif game == 2:
		draw_line(Vector2(66, 621), Vector2(894, 621), BLUE, 3, true)
		for i in balloons.size():
			if not popped[i] and elapsed >= balloons[i].y:
				var point := balloon_position(balloons[i], elapsed)
				draw_line(point + Vector2(0, 18), point + Vector2(0, 33), MUTED, 2, true)
				draw_circle(point, 21, Color.from_hsv(i / 10.0, 0.55, 0.96), true, -1.0, true)
				draw_circle(point + Vector2(-6, -7), 4, INK, true, -1.0, true)
		for bomb in bombs:
			if elapsed >= bomb.y:
				var point := bomb_position(bomb, elapsed)
				if point.y <= 621:
					draw_circle(point, 15, PINK, true, -1.0, true)
					draw_line(point, point + Vector2(9, -22), Color("#f5bf68"), 4, true)
		var ship := PackedVector2Array([Vector2(play_x, 577), Vector2(play_x - 22, 607), Vector2(play_x + 22, 607)])
		draw_colored_polygon(ship, MINT)
