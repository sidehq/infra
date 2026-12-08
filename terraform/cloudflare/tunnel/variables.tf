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

variable "api_subdomain" {
  description = "Subdominio de la API"
  type        = string
  default     = "api"
}

variable "name" {
  description = "Nombre del tunnel en Cloudflare"
  type        = string
  default     = "side-edge"
}

variable "origin" {
  description = "Service del Gateway al que el tunnel entrega todo el tráfico de la API"
  type        = string
  default     = "http://envoy-edge.envoy-gateway-system:80"
}
