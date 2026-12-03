extends Resource
class_name StoryLibrary

@export_file("*.json")	## select JSON files in the inspector
var story_files: Array[String] = []  ## store paths to json files
