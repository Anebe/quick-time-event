@abstract
class_name QTEComponentRunner
extends RefCounted

signal success
signal fail
signal start
var is_stop: bool = false
var id: String = ""

@abstract
func update(_delta: float) -> void

@abstract
func check_input(_event: InputEvent) -> void

@abstract
func reset() -> void
