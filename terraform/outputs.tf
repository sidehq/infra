output "cluster_name" {
  value = module.gke.cluster_name
}

output "cluster_location" {
  value = module.gke.cluster_location
}

output "cluster_dns_endpoint" {
  value = module.gke.dns_endpoint
}

output "cluster_nat_ip" {
  value = module.gke.nat_ip
}

output "workload_identity_gsas" {
  description = "Email de la GSA de ESO por app, para la anotación iam.gke.io/gcp-service-account de su KSA eso-<app>"
  value       = module.gke.workload_identity_gsas
}

output "neon_projects" {
  value = module.neon.projects
}

output "front_url" {
  value = module.cloudflare.front_url
}

output "pages_project_name" {
  value = module.cloudflare.pages_project_name
}

output "r2_public_urls" {
  value = module.cloudflare.r2_public_urls
}

output "maps_api_key" {
  value     = module.maps.api_key
  sensitive = true
}
