output "cluster_name" {
  value = module.cluster.name
}

output "cluster_location" {
  value = module.cluster.location
}

output "workload_identity_gsas" {
  description = "Email de la GSA de ESO por app, para la anotación iam.gke.io/gcp-service-account de su KSA eso-<app>"
  value       = module.identity.gsa_emails
}

output "dns_endpoint" {
  description = "Endpoint del control plane: gcloud container clusters get-credentials --dns-endpoint"
  value       = module.cluster.dns_endpoint
}

output "nat_ip" {
  description = "IP pública fija por la que sale todo el tráfico del cluster"
  value       = module.network.nat_ip
}
