output "cidr" {
  description = "Address range of the network."
  value       = local.cidr[terraform.workspace]
}
