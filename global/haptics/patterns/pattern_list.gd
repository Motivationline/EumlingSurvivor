class_name PatternList extends Node
## References to pre-defined patterns

enum PATTERNS {HURT}

static var patterns:Dictionary[PATTERNS, String] = {
	PATTERNS.HURT: "res://global/haptics/patterns/hurt.tres"
}

static func get_pattern(_type:PATTERNS) -> HapticsPattern:
	var pattern: HapticsPattern
	
	pattern = load(patterns[_type])
	return pattern
