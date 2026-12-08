variable "zone_id" {
  description = "ID de la zona del dominio"
  type        = string
}

variable "hsts_max_age" {
  description = "Segundos que el navegador recuerda que la zona solo va por HTTPS"
  type        = number
  default     = 15552000
}
