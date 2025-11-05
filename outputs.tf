# outputs.tf
output "instance_ids" {
  description = "IDs of created instances"
  value       = aws_instance.webserver[*].id
}

output "public_ips" {
  description = "Public IP addresses"
  value       = aws_instance.webserver[*].public_ip
}

output "private_ips" {
  description = "Private IP addresses"
  value       = aws_instance.webserver[*].private_ip
}
