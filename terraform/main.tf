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

# Un secreto <servicio>-db por base, con las claves que lee cada uno. ESO lo une a <servicio>-secrets
locals {
  database_secrets = {
    users      = { DATABASE_URL = module.neon.connections["users"].uri }
    catalog    = { DATABASE_CATALOG_URL = module.neon.connections["catalog"].uri }
    properties = { DATABASE_PROPERTIES_URL = module.neon.connections["properties"].uri }
    analytics  = { DATABASE_ANALYTICS_URL = module.neon.connections["analytics"].uri }
    keycloak = {
      DATABASE_KEYCLOAK_URL      = module.neon.connections["keycloak"].jdbc_url
      DATABASE_KEYCLOAK_USERNAME = module.neon.connections["keycloak"].user
      DATABASE_KEYCLOAK_PASSWORD = module.neon.connections["keycloak"].password
    }
  }
}

resource "google_secret_manager_secret" "database" {
  for_each  = toset(keys(local.database_secrets))
  project   = var.project
  secret_id = "${each.key}-db"

  replication {
    auto {}
  }

  depends_on = [module.gke]
}

resource "google_secret_manager_secret_version" "database" {
  for_each    = google_secret_manager_secret.database
  secret      = each.value.id
  secret_data = jsonencode(local.database_secrets[each.key])
}

module "maps" {
  source       = "./maps"
  project      = var.project
  front_origin = module.cloudflare.front_url
}
