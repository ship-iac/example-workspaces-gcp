stack {
  name  = "app"
  id    = "example-workspaces-gcp-app"
  tags  = ["env/dev"]
  after = ["/network"]
}
