@icon("uid://cbrc6nruckpqs")
class_name Shell
extends Node


signal command_executed(command: ShellCommand)

# Outcome of adding, removing or renaming a command name.
enum NameResult {
	OK, # The name was changed.
	EMPTY, # The given name is empty or blank.
	NOT_FOUND, # No command is registered under that name.
	TAKEN, # The name belongs to a different command.
	ALREADY, # The name already belongs to the same command.
	UNCHANGED, # The new name is the same as the old one.
	LAST_NAME, # The name is the only name of its command.
}

@export var simulation: Simulation2D
@export var terminal: Terminal
@export var commands: Dictionary[String, ShellCommand]
@export_multiline var ready_message: String


func _ready():
	if not simulation:
		simulation = _get_parent_simulation()
	if terminal:
		terminal.write(ready_message)


func _get_parent_simulation() -> Simulation2D:
	var parent: Node = self.get_parent()
	
	while parent:
		if parent is Simulation2D:
			return parent
		parent = parent.get_parent()
	
	return null


func get_command(command_name: String) -> ShellCommand:
	return commands.get(command_name)


func get_commands() -> Dictionary[ShellCommand, Array]:
	var grouped_commands: Dictionary[ShellCommand, Array]
	
	for command_name in commands:
		var command := commands[command_name]
		if not command:
			continue
		if not grouped_commands.has(command):
			grouped_commands[command] = []
		grouped_commands[command].append(command_name)
	
	for command in grouped_commands:
		grouped_commands[command].sort_custom(func(a: String, b: String) -> bool:
			return a.length() > b.length()
		)
	
	return grouped_commands


func get_command_names(command: ShellCommand) -> Array[String]:
	var names: Array[String]
	
	if not command:
		return names
	
	for command_name in commands:
		if commands[command_name] == command:
			names.append(command_name)
	
	return names


func rename_command(old_name: String, new_name: String) -> NameResult:
	old_name = old_name.strip_edges()
	new_name = new_name.strip_edges()
	
	if old_name.is_empty() or new_name.is_empty():
		return NameResult.EMPTY
	
	if old_name == new_name:
		return NameResult.UNCHANGED
	
	var command := get_command(old_name)
	
	if not command:
		return NameResult.NOT_FOUND
	
	var existing := get_command(new_name)
	
	if existing == command:
		return NameResult.ALREADY
	
	if existing:
		return NameResult.TAKEN
	
	commands.erase(old_name)
	commands[new_name] = command
	
	return NameResult.OK


func add_alias(command_name: String, alias: String) -> NameResult:
	command_name = command_name.strip_edges()
	alias = alias.strip_edges()
	
	if command_name.is_empty() or alias.is_empty():
		return NameResult.EMPTY
	
	var command := get_command(command_name)
	
	if not command:
		return NameResult.NOT_FOUND
	
	var existing := get_command(alias)
	
	if existing == command:
		return NameResult.ALREADY
	
	if existing:
		return NameResult.TAKEN
	
	commands[alias] = command
	
	return NameResult.OK


func remove_alias(alias: String) -> NameResult:
	alias = alias.strip_edges()
	
	if alias.is_empty():
		return NameResult.EMPTY
	
	var command := get_command(alias)
	
	if not command:
		return NameResult.NOT_FOUND
	
	if len(get_command_names(command)) <= 1:
		return NameResult.LAST_NAME
	
	commands.erase(alias)
	
	return NameResult.OK


static func describe_name_result(result: NameResult, name: String) -> String:
	match result:
		NameResult.EMPTY:
			return "Name cannot be empty."
		NameResult.NOT_FOUND:
			return "No such name: %s." % name
		NameResult.TAKEN:
			return "Name %s is already taken." % name
		NameResult.ALREADY:
			return "Name %s already belongs to this command." % name
		NameResult.UNCHANGED:
			return "The new name must differ from the current one."
		NameResult.LAST_NAME:
			return "Cannot remove the last name of a command."
	
	return ""


func execute(command_name: String, args: Array[Variant] = [], io: Terminal = null) -> bool:
	command_name = command_name.strip_edges()
	
	if not io:
		io = terminal
	
	if command_name.is_empty():
		return false
	
	var command := get_command(command_name)
	
	if not command:
		if io: io.error("No such command: %s." % command_name)
		return false
	
	@warning_ignore("redundant_await")
	var output := await command.execute(self, args, io)
	
	command_executed.emit(command)
	
	return output


func parse_and_execute(input: String, io: Terminal = null, delimiter: String = " ") -> bool:
	var input_sections: Array[String]
	
	input_sections.assign(input.split(delimiter))
	
	if input_sections.is_empty():
		return false
	
	var command_name := str(input_sections[0]).strip_edges()
	
	if command_name.is_empty():
		return false
	
	return await execute(command_name, input_sections.slice(1), io)


func sleep(sleep_time: float):
	if sleep_time <= 0:
		return
	var tree := get_tree()
	if tree:
		await tree.create_timer(sleep_time).timeout
