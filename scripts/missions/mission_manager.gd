extends RefCounted
class_name AkaiMissionManager
var missions := [
 {"id":"red_leaf", "title":"THE RED LEAF", "description":"Follow the lantern path and discover the forgotten shrine.", "objective_count":3, "progress":0, "complete":false},
 {"id":"silent_bridge", "title":"THE SILENT BRIDGE", "description":"Cross the old bridge and listen for the mountain bell.", "objective_count":2, "progress":0, "complete":false},
 {"id":"bamboo_veil", "title":"THE BAMBOO VEIL", "description":"Find the trail hidden beyond the bamboo grove.", "objective_count":3, "progress":0, "complete":false}
]
func advance() -> bool:
 var m: Dictionary = missions[0]
 if m.complete: return true
 m.progress += 1
 if m.progress >= m.objective_count: m.complete = true
 return m.complete
func current() -> Dictionary: return missions[0]
