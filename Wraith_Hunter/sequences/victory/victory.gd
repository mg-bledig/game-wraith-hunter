extends Control


func _ready():
	print_debug("[campaign] completed final_room=%s" % Game.current_level)
	await Game.play_campaign_cue($VictoryAudio, "CAMPAIGN_COMPLETE")
	await get_tree().create_timer(2.0).timeout
	Game.current_level = Game.HALLWAY
	Global.goto_scene("res://menu/menu.tscn", "campaign_complete")
