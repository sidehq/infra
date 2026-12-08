output "front_url" {
  value = module.front.url
}

output "pages_project_name" {
  value = module.front.project_name
}

output "r2_public_urls" {
  value = module.r2.public_urls
}

output "tunnel_token" {
  value     = module.tunnel.token
  sensitive = true
}
