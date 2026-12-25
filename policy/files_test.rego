package files_test

import data.files

test_allowed_names_pass if {
	files.deny == set() with input as {"files": [
		"network/main.tf",
		"network/variables.tf",
		"network/outputs.tf",
		"network/backend.tf",
		"network/provider.tf",
	]}
}

test_other_names_are_refused if {
	paths := ["_main.tf", "app/_backend.tf", "app/main.tofu", "app/main.tf.json", "main.tf/extra.tf"]
	files.deny == {sprintf("%s: file name not allowed", [path]) | some path in paths} with input as {"files": paths}
}
