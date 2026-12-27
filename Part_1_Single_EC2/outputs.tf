
output "instance_public_ip" {
  description = "Public IP of EC2 instance"
  value       = aws_instance.app_server.public_ip
}

output "frontend_url" {
  description = "Express frontend URL"
  value       = "http://${aws_instance.app_server.public_ip}:3000"
}

output "backend_url" {
  description = "Internal Flask backend URL"
  value       = "http://127.0.0.1:5000 (internal to EC2)"
}

output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.app_server.id
}
