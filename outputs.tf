output "instance_id" {
  description = "EC2 instance ID running the dealership container"
  value       = aws_instance.web.id
}

output "instance_public_ip" {
  description = "Public IP of the EC2 instance (Elastic IP if allocated, else ephemeral public IP)"
  value       = var.allocate_eip ? aws_eip.web[0].public_ip : aws_instance.web.public_ip
}

output "website_url" {
  description = "URL to reach the live Apex Motors website"
  value       = "http://${var.allocate_eip ? aws_eip.web[0].public_ip : aws_instance.web.public_ip}"
}

output "vpc_id" {
  description = "ID of the VPC created for this project"
  value       = aws_vpc.main.id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.public.id
}

output "security_group_id" {
  description = "ID of the web security group"
  value       = aws_security_group.web.id
}

output "assets_bucket_name" {
  description = "Name of the optional S3 assets bucket (if created)"
  value       = var.create_assets_bucket ? aws_s3_bucket.assets[0].bucket : null
}
