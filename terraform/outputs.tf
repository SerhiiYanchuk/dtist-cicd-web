output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "Public IPv4 address"
  value       = aws_instance.web.public_ip
}

output "public_dns" {
  description = "Public IPv4 DNS name"
  value       = aws_instance.web.public_dns
}

output "app_url" {
  description = "Application URL (available 2-3 minutes after apply)"
  value       = "http://${aws_instance.web.public_dns}/"
}

output "ssh_command" {
  description = "SSH command (PowerShell)"
  value       = "ssh -i \"$env:USERPROFILE\\.ssh\\${var.key_name}.pem\" ubuntu@${aws_instance.web.public_dns}"
}
