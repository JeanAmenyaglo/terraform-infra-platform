output "vpc_id" {
  description = "ID of the network; the security group module needs it"
  value       = aws_vpc.this.id
}

output "public_subnet_id" {
  description = "ID of the public subnet; the server module needs it"
  value       = aws_subnet.public.id
}