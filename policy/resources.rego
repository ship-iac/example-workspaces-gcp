package resources

# The one resource each component creates in each environment. The bucket ends in the made-up project
# number that lint.yml plans with.
want := {
	"dev/network": {
		"type": "google_storage_bucket_object",
		"bucket": "shipmate-example-dev-000000000000",
		"name": "workspaces/network.txt",
	},
	"dev/app": {
		"type": "google_storage_bucket_object",
		"bucket": "shipmate-example-dev-000000000000",
		"name": "workspaces/app.txt",
	},
	"prod/network": {
		"type": "google_storage_bucket_object",
		"bucket": "shipmate-example-prod-000000000000",
		"name": "workspaces/network.txt",
	},
	"prod/app": {
		"type": "google_storage_bucket_object",
		"bucket": "shipmate-example-prod-000000000000",
		"name": "workspaces/app.txt",
	},
}

got[cell] := [resource |
	some change in plan.resource_changes
	change.mode == "managed"
	resource := {
		"type": change.type,
		"bucket": object.get(change.change.after, "bucket", ""),
		"name": object.get(change.change.after, "name", ""),
	}
] if {
	some cell, plan in input.plans
}

deny contains msg if {
	some cell in (object.keys(want) | object.keys(got))
	planned := object.get(got, cell, [])
	expected := [object.get(want, cell, null)]
	planned != expected
	msg := sprintf("%s: plans %v, want %v", [cell, planned, expected])
}
