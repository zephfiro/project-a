extends Node
var weakness: String = ""
func multiplier(element: String) -> float:
	return 1.5 if element != "" and element == weakness else 1.0
