output "security_group_id" {
  description = "ID of the web firewall; the server module attaches it"
  value       = aws_security_group.web.id
}