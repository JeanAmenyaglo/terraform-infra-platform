output "web_url" {
  description = "Open this in a browser to see the production page"
  value       = "http://${module.web_server.public_ip}"
}

output "instance_id" {
  description = "ID of the production server"
  value       = module.web_server.instance_id
}