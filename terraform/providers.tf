# Las keys vacías se completan con: terraform init -backend-config=r2.s3.tfbackend
terraform {
  backend "s3" {
    bucket = ""
    key    = ""
    endpoints = {
      s3 = ""
    }

    region         = "auto"
    use_lockfile   = true
    use_path_style = true

    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
  }
}

# Credenciales por ADC (`gcloud auth application-default login`), sin key JSON
provider "google" {
  project = var.project
  region  = var.region
}

# La API key sale de NEON_API_KEY
provider "neon" {}

# El token sale de CLOUDFLARE_API_TOKEN
provider "cloudflare" {}
