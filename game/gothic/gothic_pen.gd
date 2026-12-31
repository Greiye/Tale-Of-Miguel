class_name GothicPen
## The strokes that the frames, rules, bars and the night sky are made of. Each draws on a canvas item, given by its RID.


static func area(on: RID, points: PackedVector2Array, colors: PackedColorArray) -> void:
	RenderingServer.canvas_item_add_polygon(on, points, colors)


static func stroke(on: RID, points: PackedVector2Array, color: Color, width: float) -> void:
	RenderingServer.canvas_item_add_polyline(on, points, PackedColorArray([color]), width, true)


static func closed(on: RID, points: PackedVector2Array, color: Color, width: float) -> void:
	var round_trip := points.duplicate()
	round_trip.append(points[0])
	round_trip.append(points[0].lerp(points[1], 0.5)) # so the first corner is as sharp as the others
	stroke(on, round_trip, color, width)


## A rectangle that goes from one colour at the top to another at the bottom.
static func shaded(on: RID, rect: Rect2, top: Color, low: Color) -> void:
	area(on, corners(rect), PackedColorArray([top, top, low, low]))


static func corners(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])


static func diamond(on: RID, at: Vector2, size: float, color: Color, stretch: float = 1.0) -> void:
	area(on, PackedVector2Array([at + Vector2(0, -size), at + Vector2(size * stretch, 0), at + Vector2(0, size), at + Vector2(-size * stretch, 0)]), PackedColorArray([color]))


static func arc(middle: Vector2, radius: float, from: float, to: float, steps: int = 12) -> PackedVector2Array:
	var made := PackedVector2Array()
	for i in steps + 1:
		made.append(middle + Vector2.from_angle(lerpf(from, to, float(i) / steps)) * radius)
	return made


## A thin line round a rectangle that bends in at the corners, with a small diamond and two curls in each bend.
static func filigree(on: RID, rect: Rect2, bend: float, color: Color, width: float) -> void:
	var points := corners(rect)
	var line := PackedVector2Array()
	for i in 4:
		var in_x := Vector2.RIGHT if i in [0, 3] else Vector2.LEFT
		var in_y := Vector2.DOWN if i < 2 else Vector2.UP
		var first := in_y if i % 2 == 0 else in_x # the way round goes from this side to the other
		var second := in_x if i % 2 == 0 else in_y
		for k in 9:
			line.append(points[i] + (first * cos(k / 8.0 * PI / 2.0) + second * sin(k / 8.0 * PI / 2.0)) * bend)
		diamond(on, points[i] + (in_x + in_y) * bend * 0.3, bend * 0.2, color)
		for way in [[in_x, in_y], [in_y, in_x]]:
			var curl := PackedVector2Array()
			for k in 11:
				var turn : float = k / 10.0 * PI * 1.35
				var wide := bend * 0.24 * (1.0 - k * 0.045)
				curl.append(points[i] + way[0] * (bend * 1.25 - cos(turn) * wide) + way[1] * (bend * 0.05 + sin(turn) * wide))
			stroke(on, curl, color, width * 0.8)
	closed(on, line, color, width)


## A row of pointed arches, each with a small diamond in it.
static func tracery(on: RID, rect: Rect2, color: Color, width: float) -> void:
	var many := maxi(roundi(rect.size.x / (rect.size.y * 1.15)), 1)
	var wide := rect.size.x / many
	var foot := rect.end.y - rect.size.y * 0.22
	var tall := foot - rect.position.y
	for i in many:
		var left := rect.position.x + i * wide
		for shrink in [0.0, 0.13]:
			var x : float = left + wide * shrink
			var span : float = wide * (1.0 - shrink * 2.0)
			var up : float = tall * (1.0 - shrink * 1.6)
			var arch := PackedVector2Array([Vector2(x, rect.end.y)])
			for k in 9: # two arcs that meet in a point
				var turn := k / 8.0 * PI / 3.0
				arch.append(Vector2(x + span * (1.0 - cos(turn)), foot - up * sin(turn) / sin(PI / 3.0)))
			for k in range(7, -1, -1):
				var turn := k / 8.0 * PI / 3.0
				arch.append(Vector2(x + span * cos(turn), foot - up * sin(turn) / sin(PI / 3.0)))
			arch.append(Vector2(x + span, rect.end.y))
			stroke(on, arch, color if shrink == 0.0 else Color(color, color.a * 0.6), width)
		diamond(on, Vector2(left + wide / 2.0, foot - tall * 0.2), rect.size.y * 0.1, color)
	stroke(on, PackedVector2Array([Vector2(rect.position.x, rect.end.y), rect.end]), color, width)


## A long six-sided shape: a bar with pointed ends.
static func pointed(rect: Rect2, tip: float) -> PackedVector2Array:
	var y := rect.get_center().y
	return PackedVector2Array([Vector2(rect.position.x, y), Vector2(rect.position.x + tip, rect.position.y), Vector2(rect.end.x - tip, rect.position.y),
			Vector2(rect.end.x, y), Vector2(rect.end.x - tip, rect.end.y), Vector2(rect.position.x + tip, rect.end.y)])
