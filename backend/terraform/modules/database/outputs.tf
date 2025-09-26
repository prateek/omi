output "redis_endpoint" {
  description = "Redis endpoint"
  value = coalesce(
    try(module.aws_redis[0].endpoint, ""),
    try(module.gcp_redis[0].host, ""),
    try(module.azure_redis[0].hostname, "")
  )
}

output "redis_port" {
  description = "Redis port"
  value = var.redis_port
}

output "redis_connection_string" {
  description = "Redis connection string"
  value = var.enable_redis ? coalesce(
    try("redis://${module.aws_redis[0].endpoint}", ""),
    try("redis://${module.gcp_redis[0].host}:${var.redis_port}", ""),
    try("redis://${module.azure_redis[0].hostname}:${var.redis_port}", "")
  ) : ""
}

output "redis_auth_enabled" {
  description = "Whether Redis authentication is enabled"
  value = coalesce(
    try(module.aws_redis[0].auth_token_enabled, false),
    try(module.gcp_redis[0].auth_enabled, false),
    try(true, false)  # Azure always requires auth
  )
}