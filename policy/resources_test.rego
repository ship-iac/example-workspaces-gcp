package resources_test

import data.resources

plan(changes) := {"resource_changes": changes}

create(resource) := {
	"mode": "managed",
	"type": resource.type,
	"change": {"after": {"bucket": resource.bucket, "name": resource.name}},
}

good := {cell: plan([create(resource)]) | some cell, resource in resources.want}

refused(plans) if count(resources.deny) == 1 with input as {"plans": plans}

app := resources.want["dev/app"]

test_listed_resources_pass if {
	resources.deny == set() with input as {"plans": good}
}

test_other_name_is_refused if {
	refused(object.union(good, {"dev/app": plan([create(object.union(app, {"name": "workspaces/App.txt"}))])}))
}

test_other_bucket_is_refused if {
	refused(object.union(good, {"dev/app": plan([create(object.union(app, {"bucket": "another-bucket"}))])}))
}

test_other_type_is_refused if {
	refused(object.union(good, {"dev/app": plan([create(object.union(app, {"type": "google_storage_bucket"}))])}))
}

test_second_resource_is_refused if {
	extra := {"mode": "managed", "type": "terraform_data", "change": {"after": {}}}
	refused(object.union(good, {"dev/app": plan([create(app), extra])}))
}

test_missing_resource_is_refused if {
	refused(object.union(good, {"dev/app": plan([])}))
}

test_missing_component_is_refused if {
	refused(object.remove(good, ["dev/app"]))
}

test_unlisted_component_is_refused if {
	refused(object.union(good, {"dev/extra": plan([create(app)])}))
}

test_no_plans_is_refused if {
	count(resources.deny) == count(resources.want) with input as {}
}

test_unlisted_component_without_resources_is_refused if {
	refused(object.union(good, {"dev/extra": plan([])}))
}
