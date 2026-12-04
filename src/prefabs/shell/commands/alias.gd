class_name ShellCommandAlias
extends ShellCommand


func _on_execute(shell: Shell, args: Array[Variant] = [], io: Terminal = null) -> bool:
	var command_name := str(args[0])
	var alias := str(args[1])
	
	var result := shell.add_alias(command_name, alias)
	
	if result != Shell.NameResult.OK:
		if io:
			var subject := command_name if result == Shell.NameResult.NOT_FOUND else alias
			io.error(Shell.describe_name_result(result, subject))
		return false
	
	if io: io.success("Added name %s for %s." % [alias, command_name])
	return true
