class_name ShellCommandUnalias
extends ShellCommand


func _on_execute(shell: Shell, args: Array[Variant] = [], io: Terminal = null) -> bool:
	var alias := str(args[0])
	
	var result := shell.remove_alias(alias)
	
	if result != Shell.NameResult.OK:
		if io: io.error(Shell.describe_name_result(result, alias))
		return false
	
	if io: io.success("Removed name %s." % alias)
	return true
