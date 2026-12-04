class_name ShellCommandRename
extends ShellCommand


func _on_execute(shell: Shell, args: Array[Variant] = [], io: Terminal = null) -> bool:
	var old_name := str(args[0])
	var new_name := str(args[1])
	
	var result := shell.rename_command(old_name, new_name)
	
	if result != Shell.NameResult.OK:
		if io:
			var subject := old_name if result == Shell.NameResult.NOT_FOUND else new_name
			io.error(Shell.describe_name_result(result, subject))
		return false
	
	if io: io.success("Renamed %s to %s." % [old_name, new_name])
	return true
