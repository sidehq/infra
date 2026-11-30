variable "project" {
  description = "ID del proyecto de GCP"
  type        = string
}

variable "workload_pool" {
  description = "Workload pool del cluster (<project>.svc.id.goog)"
  type        = string
}

variable "workload_identities" {
  description = "Una GSA eso-<clave> por namespace, ligada a la KSA eso-<clave>; solo lee los secrets que empiezan con secret_prefix"
  type = map(object({
    namespace     = string
    secret_prefix = string
  }))

  validation {
    condition     = alltrue([for wi in values(var.workload_identities) : endswith(wi.secret_prefix, "-")])
    error_message = "secret_prefix debe terminar en '-' para que 'users' no abarque también 'users2-*'."
  }
}
