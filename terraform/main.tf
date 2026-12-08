module "gke" {
  source  = "./gke"
  project = var.project
  region  = var.region
  zone    = var.zone
}

module "neon" {
  source    = "./neon"
  region_id = var.neon_region_id
}

module "cloudflare" {
  source             = "./cloudflare"
  account_id         = var.cloudflare_account_id
  zone_id            = var.cloudflare_zone_id
  domain             = var.domain
  pages_project_name = var.pages_project_name
  admin_emails       = var.admin_emails
}

# El token del tunnel va directo a Secret Manager, de donde lo lee cloudflared por ESO
resource "google_secret_manager_secret" "tunnel_token" {
  project   = var.project
  secret_id = "cloudflare-tunnel-token"

  replication {
    auto {}
  }

  depends_on = [module.gke]
}

resource "google_secret_manager_secret_version" "tunnel_token" {
  secret      = google_secret_manager_secret.tunnel_token.id
  secret_data = module.cloudflare.tunnel_token
}

module "maps" {
  source       = "./maps"
  project      = var.project
  front_origin = module.cloudflare.front_url
}
