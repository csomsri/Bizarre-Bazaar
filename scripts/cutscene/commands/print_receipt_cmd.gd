class_name PrintReceiptCommand
extends CutsceneCommand

const MAX_LINE_WIDTH := 40

var credits:bool
var with_sound:bool

func _init(credits_in:bool=false, with_sound_in:bool=true) ->void:
	credits = credits_in
	with_sound = with_sound_in

func execute(ctx: CutsceneContext) -> void:
	# build lines printed on the receipt based on player stats
	var lines: Array[String] = [
		_center("BIZARRE BAZAAR"),
		_center("NIGHT %d SHIFT REPORT" %ctx.shift),
		_center("10:00 PM - 6:00 AM"),
		_divider(),
		_row("Balance", "$%d"%ctx.stats["balance"]),
		_row("Thieves caught", str(ctx.stats["thieves_caught"])),
		_row("Robbers defeated", str(ctx.stats["robbers_defeated"])),
		_row("Boss trust", str(ctx.stats["boss_trust"])+"%"),
		_divider(),
		_center("THANKS, SEE YA!"),
	]
	
	# credits lines (used only in win cutscene)
	var credits_lines:Array[String] = [
		_divider(),
		_center("CREDITS"),
		_divider(),
		_row("Logic:", "Hugo Alvarado"),
		_row("NPCs:", "Chotrawit Benko"),
		_row("UI:", "A. Henriquez Zetino"),
		_row("Physics:", "Gerardo Barriga"),
		_row("Narrative:", "Sasa Antunovic"),
		_row("Lvl Design:", "S. Singh Ahuja"),
		_divider(),
		_center("STEAM RATING: 99/100"), # better than GTAIV
	]
	if credits:
		ctx.clock.print_receipt(lines, credits_lines, with_sound)
	else:
		ctx.clock.print_receipt(lines)
		
	await ctx.clock.receipt_printed
	
func skip(ctx: CutsceneContext) -> void:
	ctx.clock.hide_receipt()

#helpers for printing end of shift report, organized as a receipt
# text: value (e.g. Boss trust: 70%)
func _row(text:String, val:String) -> String:
	return text.rpad(MAX_LINE_WIDTH - val.length()) + val
	
# centered title via adding 1/2 the gap to the left, e.g. Bizzare bazzar
func _center(text:String) -> String:
	return text
	
# dashed vidivider
func _divider() -> String:
	return "-".repeat(MAX_LINE_WIDTH)
