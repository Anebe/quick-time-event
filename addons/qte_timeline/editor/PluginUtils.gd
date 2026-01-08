@tool
class_name QteTimelineUtils
extends Object

static var zoom = 1.0
static var _pixels_per_second: float = 100.0

static func converter_to_time(pixels: float) -> float:
	return pixels/(_pixels_per_second * zoom)

static func converter_to_pixel(time: float) -> float:
	return time * (_pixels_per_second * zoom)
