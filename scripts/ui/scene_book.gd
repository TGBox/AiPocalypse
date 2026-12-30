class_name SceneBook
extends RefCounted

## Knows which picture belongs to which dialog or page of the chronicle.
## A look like {"scene": "kuehlwagen"} shows a scene instead of a face.


static func has(id: String) -> bool:
	return RoadScenes.IDS.has(id) or ThingScenes.IDS.has(id) or FindScenes.IDS.has(id) or PlaceScenes.IDS.has(id) or MonsterScenes.IDS.has(id) or HomeScenes.IDS.has(id) or TownScenes.IDS.has(id) or JobScenes.IDS.has(id) or StuttgartScenes.IDS.has(id) or HeirScenes.has(id) or DailyScenes.IDS.has(id) or id == SurpriseScenes.ID


## Whoever has a face keeps it, everything else gets the scene with that name, if there is one.
static func look_for(look: Dictionary, id: String) -> Dictionary:
	return {"scene": id} if look.is_empty() and has(id) else look


static func draw(id: String, node: String, painter: ScenePainter) -> void:
	if RoadScenes.IDS.has(id):
		RoadScenes.draw(id, node, painter)
	elif ThingScenes.IDS.has(id):
		ThingScenes.draw(id, node, painter)
	elif PlaceScenes.IDS.has(id):
		PlaceScenes.draw(id, node, painter)
	elif MonsterScenes.IDS.has(id):
		MonsterScenes.draw(id, node, painter)
	elif HomeScenes.IDS.has(id):
		HomeScenes.draw(id, node, painter)
	elif TownScenes.IDS.has(id):
		TownScenes.draw(id, node, painter)
	elif JobScenes.IDS.has(id):
		JobScenes.draw(id, node, painter)
	elif StuttgartScenes.IDS.has(id):
		StuttgartScenes.draw(id, node, painter)
	elif HeirScenes.has(id):
		HeirScenes.draw(id, node, painter)
	elif DailyScenes.IDS.has(id):
		DailyScenes.draw(id, node, painter)
	elif id == SurpriseScenes.ID:
		SurpriseScenes.draw(node, painter)
	else:
		FindScenes.draw(id, painter)
