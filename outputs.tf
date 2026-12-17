output "api_url" {
  value = "http://${aws_instance.api.public_ip}"
}

output "ssh_api" {
  value = "ssh ubuntu@${aws_instance.api.public_ip}"
}


output "app_url" {
  value = "http://${aws_lb.app.dns_name}"
}

output "deployed_versions" {
  value = {
    infra = var.infra_version
    app   = var.app_version
  }
}
