extends Node
## App-wide MODEL state shared by the menus, level select, scene transitions and options.
## It only holds the models. Gameplay data and rules live in Resources/scripts/Model (GameConfig, LevelModel, ...).

var session := SessionModel.new() # chosen level, "new game" button
var options := OptionsModel.new() # fullscreen, vsync, fps counter
