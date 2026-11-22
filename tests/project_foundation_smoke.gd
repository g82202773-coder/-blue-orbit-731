extends SceneTree

# Read the project file directly. In --script mode, ProjectSettings may not
# expose all project settings before the editor/project bootstrap has run.
# ConfigFile validates the actual checked-in project.godot configuration.

func _initialize() -> void:
    var config := ConfigFile.new()
    var load_error := config.load("res://project.godot")
    assert(load_error == OK, "Could not load project.godot: %s" % error_string(load_error))
    if load_error != OK:
        quit(1)
        return

    _check_value(config, "application", "config/name", "LIFE EMPIRE")
    _check_value(config, "application", "run/main_scene", "res://scenes/main.tscn")
    _check_value(config, "rendering", "renderer/rendering_method", "gl_compatibility")
    _check_value(config, "rendering", "renderer/rendering_method.mobile", "gl_compatibility")

    var features: PackedStringArray = config.get_value("application", "config/features", PackedStringArray())
    assert(features.has("4.7"), "Project must remain pinned to Godot 4.7.")
    assert(features.has("GL Compatibility"), "Project must declare the GL Compatibility renderer.")

    var orientation: int = int(config.get_value("display", "window/handheld/orientation", -1))
    assert(orientation == 0, "Android project must remain landscape-oriented.")

    var game_state_autoload: String = str(config.get_value("autoload", "GameState", ""))
    assert(game_state_autoload.ends_with("res://scripts/game_state.gd"), "GameState autoload must point to the canonical game-state script.")

    var required_files := [
        "res://scenes/main.tscn",
        "res://scripts/main.gd",
        "res://scripts/game_state.gd",
        "res://scripts/pedestrian.gd",
        "res://scripts/traffic_vehicle.gd",
        "res://tests/economy_smoke.gd",
        "res://tests/world_scene_smoke.tscn"
    ]
    for path in required_files:
        assert(FileAccess.file_exists(path), "Required Phase 1 project file is missing: %s" % path)

    print("LIFE EMPIRE foundation checks passed: Godot 4.7, landscape Android, GL Compatibility, main scene, GameState and core tests.")
    quit(0)

func _check_value(config: ConfigFile, section: String, key: String, expected: String) -> void:
    var actual := str(config.get_value(section, key, ""))
    assert(actual == expected, "Project setting %s/%s expected '%s', got '%s'." % [section, key, expected, actual])
