variable "account_id" {
  description = "ID de la cuenta de Cloudflare"
  type        = string
}

variable "zone_id" {
  description = "ID de la zona del dominio"
  type        = string
}

variable "domain" {
  description = "Dominio de la zona"
  type        = string
}

variable "front_subdomain" {
  description = "Subdominio del front"
  type        = string
  default     = "app"
}

variable "api_subdomain" {
  description = "Subdominio de la API; el tunnel lo sirve y Access lo protege"
  type        = string
  default     = "api"
}

variable "pages_project_name" {
  description = "Nombre del proyecto de Pages"
  type        = string
}

variable "api_prefixes" {
  description = "Prefijo de path de cada servicio en api.<dominio>; el Gateway lo quita antes de llegar al servicio"
  type        = list(string)
  default     = ["users", "catalog", "properties", "analytics"]
}

variable "admin_emails" {
  description = "Correos que pasan Access delante de la API de admin"
  type        = list(string)
}
