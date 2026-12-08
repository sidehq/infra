output "token" {
  description = "Lo lee cloudflared por ESO desde cloudflare-tunnel-token"
  value       = data.cloudflare_zero_trust_tunnel_cloudflared_token.this.token
  sensitive   = true
}
