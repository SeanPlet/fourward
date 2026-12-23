class_name CleanMotion
extends Resource
## Fixture: a simulation script may name simulation classes, their paths and data paths.

const CORE_SCRIPT: String = "res://scripts/core/clean_types.gd"
const DATA: String = "res://resources/movement/movement_config.tres"

var types: CleanTypes = null
var mode: CleanTypes.Mode = CleanTypes.Mode.FIRST
