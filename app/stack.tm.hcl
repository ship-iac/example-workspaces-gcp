stack {
  name  = "app"
  id    = "example-workspaces-gcp-app"
  tags  = ["env/dev", "env/prod"]
  after = ["/network"]
}
