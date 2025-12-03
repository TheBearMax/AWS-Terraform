resource "aws_secretsmanager_secret" "db_conn" {
  name        = "/max/${var.environment}/postgres"
  description = "postgres secrets"
  tags        = var.base-tags
}

resource "aws_secretsmanager_secret_version" "db_conn_default" {
  secret_id     = aws_secretsmanager_secret.db_conn.id
  secret_string = <<EOF
   {
    "user": "max",
    "password": "changethispassword",
    "database": "thisisnotarealdatabasename",
    "host": "fakehostname.${var.region}.rds.amazonaws.com",
    "port": "5432"
   }
EOF
  lifecycle {
    ignore_changes = [secret_string]
  }
  depends_on = [
    aws_secretsmanager_secret.db_conn
  ]
}

resource "aws_secretsmanager_secret" "auth_secrets" {
  name        = "/max/${var.environment}/authsecrets"
  description = "auth secrets"
  tags        = var.base-tags
}

resource "aws_secretsmanager_secret_version" "auth_secrets_default" {
  secret_id     = aws_secretsmanager_secret..id
  secret_string = <<EOF
   {
    "clientId": "1234",
    "clientSecret": "thisisasecret"
   }
EOF
  lifecycle {
    ignore_changes = [secret_string]
  }
  depends_on = [
    aws_secretsmanager_secret.auth_secrets
  ]
}
