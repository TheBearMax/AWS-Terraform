data "aws_route53_zone" "primary" {
  name         = var.tbm_base_domain_name
  private_zone = false
}

resource "aws_route53_record" "www" {
  zone_id = data.aws_route53_zone.primary.zone_id
  name    = var.subdomain_prefix
  type    = "A"

  alias {
    name                   = aws_lb.tbm-alb.dns_name
    zone_id                = aws_lb.tbm-alb.zone_id
    evaluate_target_health = true
  }
}
