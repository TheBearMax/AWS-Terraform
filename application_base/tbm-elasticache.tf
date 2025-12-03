resource "aws_elasticache_subnet_group" "redis" {
  name        = "${var.environment}-redis-subnet-group"
  description = "Subnet group for the tbm-${var.environment} ElastiCache cluster"

  subnet_ids = data.terraform_remote_state.infrastructure_base.outputs.subnets_private_list
}

resource "aws_elasticache_replication_group" "tbm_elasticache_tf" {
  replication_group_id          = "${var.environment}-tbm-redis-cache"
  replication_group_description = "tbm redis cache"
  engine                        = "redis"
  node_type                     = "cache.t4g.micro"
  //num_cache_clusters            = 1
  parameter_group_name          = "default.redis7"
  //engine_version                = "7.0"
  port                       = 6379
  subnet_group_name          = aws_elasticache_subnet_group.redis.name
  at_rest_encryption_enabled = true
  transit_encryption_enabled = true
  security_group_ids = [
    data.terraform_remote_state.infrastructure_base.outputs.security_group_ingress_internal_ssh,
    data.terraform_remote_state.infrastructure_base.outputs.security_group_ingress_internal_https,
    data.terraform_remote_state.infrastructure_base.outputs.elasticache_ingress_max_redis
  ]

  tags = var.base-tags
}

resource "aws_elasticache_cluster" "replica" {
  count                = 1
  cluster_id           = "${var.environment}-tbm-redis-${count.index}"
  replication_group_id = aws_elasticache_replication_group.tbm_elasticache_tf.id
}
