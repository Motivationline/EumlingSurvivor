class_name PatternList extends Node
## References to pre-defined patterns

enum PATTERNS {HURT, DEATH, GAMBA_1, GAMBA_2, GAMBA_3, GAMBA_4}

static var patterns: Dictionary[PATTERNS, String] = {
	PATTERNS.HURT: "res://global/haptics/patterns/hurt.tres",
	PATTERNS.DEATH: "res://global/haptics/patterns/death.tres",
	PATTERNS.GAMBA_1: "res://global/haptics/patterns/gamba_1.tres",
	PATTERNS.GAMBA_2: "res://global/haptics/patterns/gamba_2.tres",
	PATTERNS.GAMBA_3: "res://global/haptics/patterns/gamba_3.tres",
	PATTERNS.GAMBA_4: "res://global/haptics/patterns/gamba_4.tres",
}

static func get_pattern(_type: PATTERNS) -> HapticsPattern:
	var pattern: HapticsPattern
	
	pattern = load(patterns[_type])
	return pattern
