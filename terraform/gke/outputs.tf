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
