output "public_ip" {
  description = "Public IP address of the server; open it in a browser to see the page"
  value       = aws_instance.web.public_ip
}

output "instance_id" {
  description = "ID of the server"
  value       = aws_instance.web.id
}