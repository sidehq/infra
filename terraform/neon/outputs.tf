output "projects" {
  description = "Project, host, base y role por servicio (sin credenciales)"
  value = {
    for k, p in neon_project.this : k => {
      id       = p.id
      host     = p.database_host
      database = p.database_name
      role     = p.database_user
    }
  }
}

output "connections" {
  description = "Conexión directa por servicio, con credenciales, para llevarla a Secret Manager"
  value = {
    for k, p in neon_project.this : k => {
      # Neon la entrega como postgres://, que SQLAlchemy no acepta
      uri      = replace(p.connection_uri, "postgres://", "postgresql://")
      jdbc_url = "jdbc:postgresql://${p.database_host}/${p.database_name}?sslmode=require"
      user     = p.database_user
      password = p.database_password
    }
  }
  sensitive = true
}
