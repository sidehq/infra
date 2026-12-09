variable "project" {
  description = "ID del proyecto de GCP"
  type        = string
}

variable "region" {
  description = "Región de la red y la subnet"
  type        = string
}

variable "zone" {
  description = "Zona del cluster (zonal: el tráfico entre pods no cruza zonas)"
  type        = string
}

variable "name" {
  description = "Prefijo de la VPC, la subnet, el cluster y los node pools"
  type        = string
  default     = "side"
}

variable "node_pools" {
  description = "Node pools spot por nombre: el tipo de máquina y cuántos nodos lleva cada uno"
  type = map(object({
    machine_type = string
    node_count   = number
  }))
  default = {
    medium = { machine_type = "e2-standard-4", node_count = 2 }
    small  = { machine_type = "e2-standard-2", node_count = 2 }
  }
}

variable "workload_identities" {
  description = "Una GSA de ESO por namespace; cada una solo lee los secrets de Secret Manager con su prefijo"
  type = map(object({
    namespace     = string
    secret_prefix = string
  }))
  default = {
    keycloak   = { namespace = "keycloak", secret_prefix = "keycloak-" }
    users      = { namespace = "users-ms", secret_prefix = "users-" }
    catalog    = { namespace = "catalog-ms", secret_prefix = "catalog-" }
    properties = { namespace = "properties-ms", secret_prefix = "properties-" }
    analytics  = { namespace = "analytics-ms", secret_prefix = "analytics-" }
    # El token de R2 es de plataforma; ORS solo lee ese grupo
    ors        = { namespace = "ors", secret_prefix = "platform-r2-" }
    cloudflare = { namespace = "cloudflare", secret_prefix = "cloudflare-" }
    # La usa el ClusterSecretStore para lo que de verdad comparten varias apps
    shared = { namespace = "external-secrets", secret_prefix = "shared-" }
  }
}
