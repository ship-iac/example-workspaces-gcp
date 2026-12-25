package files

allowed := {"main.tf", "variables.tf", "outputs.tf", "backend.tf", "provider.tf"}

deny contains msg if {
	some path in input.files
	name := regex.replace(path, "^.*/", "")
	not name in allowed
	msg := sprintf("%s: file name not allowed", [path])
}
