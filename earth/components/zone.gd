class_name EarthZone
extends Node2D

@export var bounds: Rect2i = Rect2i(0, 0, 1920, 1152)
@export var display_name: String
@onready var depth: Node2D = $Depth
@onready var markers: Node2D = $ArrivalPoints
@onready var portals: Node2D = $Portals
