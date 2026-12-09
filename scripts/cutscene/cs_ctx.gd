
class_name CutsceneContext
extends RefCounted


var player # TODO: player should have a class 
var host:Node
var camera:Camera3D
var camera_shots:Dictionary 
var cutscene_ui:CanvasLayer
var clock:WallClock
var shift:int
var stats:Dictionary
var day_night:Node3D
var props:Dictionary
var paths: Dictionary

var light_manager: LightManager

# NOT USED
var fog_volumes: Array[FogVolume]
var fog_densities: Dictionary 
var fog_tween: Tween
