extends RefCounted
class_name SpriteSheetFrames
## 필드 스프라이트 시트를 walk_*/idle_* 애니메이션으로 자른다.
## 플레이어(FieldPlayer)와 인물(PlantFigure)이 같이 쓴다.
##
## 시트 규격: 0행 idle(앞) · 1행 걷기 아래 · 2행 걷기 위 · 3행 걷기 왼쪽 · 4행 걷기 오른쪽.
## 칸은 가로:세로 = 2:3 이고, 해상도와 상관없이 게임에서는 CELL 크기로 그린다.
## 그래서 열 수 · 배율 · 필터는 시트 크기에서 알아낸다.
##   정식 시트 768x960 = 칸 128x192(2배 해상도), 6열
##   임시 시트(_tmp) 512x480 = 칸 64x96, 8열

const DIRECTIONS: Array[String] = ["down", "up", "left", "right"]
## 게임에서 한 칸이 차지하는 크기(월드 픽셀).
const CELL: Vector2 = Vector2(64.0, 96.0)
const DEFAULT_ROWS: int = 5
## 걸을 때 쓸 행 번호. 아래·위·왼쪽·오른쪽 순서.
const DEFAULT_WALK_ROWS: PackedInt32Array = [1, 2, 3, 4]
## 제자리에 설 때 쓸 행 번호. 걷기 행과 같으면 그 행의 첫 프레임만 쓴다.
const DEFAULT_IDLE_ROWS: PackedInt32Array = [0, 2, 3, 4]


## 시트 한 칸의 실제 픽셀 크기.
static func frame_size_of(sheet: Texture2D, rows: int = DEFAULT_ROWS) -> Vector2:
	var height: float = float(sheet.get_height()) / float(maxi(rows, 1))
	return Vector2(height * CELL.x / CELL.y, height)


## 시트의 열(프레임) 수.
static func columns_of(sheet: Texture2D, rows: int = DEFAULT_ROWS) -> int:
	return maxi(roundi(float(sheet.get_width()) / frame_size_of(sheet, rows).x), 1)


## 시트 한 칸을 CELL 크기로 그리는 배율.
static func draw_scale_of(sheet: Texture2D, rows: int = DEFAULT_ROWS) -> float:
	return CELL.y / frame_size_of(sheet, rows).y


## 원래 크기로 그리는 시트는 도트가 또렷하게(최근접), 줄여 그리는 고해상도 시트는 부드럽게 그린다.
static func filter_of(sheet: Texture2D, rows: int = DEFAULT_ROWS) -> CanvasItem.TextureFilter:
	if draw_scale_of(sheet, rows) < 1.0:
		return CanvasItem.TEXTURE_FILTER_LINEAR
	return CanvasItem.TEXTURE_FILTER_NEAREST


## 걷기 행과 idle 행이 같으면 그 행의 첫 프레임(서 있는 자세)을 idle 로,
## 다르면 idle 행 전체를 전용 idle 애니메이션(idle_fps)으로 만든다.
static func build(
	sheet: Texture2D,
	rows: int = DEFAULT_ROWS,
	walk_rows: PackedInt32Array = DEFAULT_WALK_ROWS,
	idle_rows: PackedInt32Array = DEFAULT_IDLE_ROWS,
	fps: float = 10.0,
	idle_fps: float = 5.0
) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var frame_size: Vector2 = frame_size_of(sheet, rows)
	var columns: int = columns_of(sheet, rows)
	for i: int in DIRECTIONS.size():
		var walk_row: int = _row_at(walk_rows, i, 0, rows)
		var idle_row: int = _row_at(idle_rows, i, walk_row, rows)
		_add_row(frames, sheet, StringName("walk_%s" % DIRECTIONS[i]), walk_row, frame_size, columns, fps)
		if idle_row == walk_row:
			_add_row(frames, sheet, StringName("idle_%s" % DIRECTIONS[i]), idle_row, frame_size, 1, fps)
		else:
			_add_row(frames, sheet, StringName("idle_%s" % DIRECTIONS[i]), idle_row, frame_size, columns, idle_fps)
	return frames


## 한 줄짜리 시트(예: 앉은 자세)를 animation_name 애니메이션으로 더한다.
static func add_strip(frames: SpriteFrames, sheet: Texture2D, animation_name: StringName, fps: float) -> void:
	_add_row(frames, sheet, animation_name, 0, frame_size_of(sheet, 1), columns_of(sheet, 1), fps)


## 줄마다 방향이 하나씩인 시트(예: 서 있는 자세 — 위 · 왼쪽 · 오른쪽)로 이미 만든 애니메이션을 바꿔 끼운다.
static func replace_rows(
	frames: SpriteFrames, sheet: Texture2D, animation_names: Array[StringName], fps: float
) -> void:
	var rows: int = animation_names.size()
	for row: int in rows:
		if frames.has_animation(animation_names[row]):
			frames.remove_animation(animation_names[row])
		_add_row(frames, sheet, animation_names[row], row, frame_size_of(sheet, rows), columns_of(sheet, rows), fps)


static func _row_at(list: PackedInt32Array, index: int, fallback: int, rows: int) -> int:
	if index >= list.size():
		return fallback
	return clampi(list[index], 0, rows - 1)


static func _add_row(
	frames: SpriteFrames,
	sheet: Texture2D,
	animation_name: StringName,
	row: int,
	frame_size: Vector2,
	columns: int,
	fps: float
) -> void:
	frames.add_animation(animation_name)
	frames.set_animation_speed(animation_name, fps)
	for column: int in columns:
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(Vector2(column, row) * frame_size, frame_size)
		# 이웃 프레임의 픽셀이 새어 들어오는 것(테두리 지지직거림)을 막는다.
		atlas.filter_clip = true
		frames.add_frame(animation_name, atlas)
