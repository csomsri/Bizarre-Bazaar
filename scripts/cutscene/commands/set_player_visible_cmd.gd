class_name SetPlayerVisibleCommand
extends CutsceneCommand

var is_visible: bool

func _init(visible_in: bool) -> void:
	is_visible = visible_in

# toggle visibility of the player and the gun
func execute(ctx: CutsceneContext) -> void:
	if ctx.player == null:
		push_error("[SetPlayerVisibleCommand] player not set in context")
		return
	ctx.player.set_body_visible(is_visible)

func skip(ctx: CutsceneContext) -> void:
	execute(ctx)
