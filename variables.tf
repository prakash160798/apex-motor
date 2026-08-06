variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name prefix used to tag and name all resources"
  type        = string
  default     = "apex-motors"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "availability_zone" {
  description = "Availability zone for the public subnet"
  type        = string
  default     = "us-east-1a"
}

variable "instance_type" {
  description = "EC2 instance type for the dealership host"
  type        = string
  default     = "t3.micro"
}

variable "key_pair_name" {
  description = "Name of an existing EC2 key pair used for SSH access"
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "CIDR block allowed to SSH into the EC2 instance (restrict this to your IP in production)"
  type        = string
  default     = "0.0.0.0/0"
}

variable "docker_image" {
  description = "Docker Hub image (including tag) to run on the EC2 instance"
  type        = string
  default     = "yourdockerhubuser/apex-motors:latest"
}

variable "allocate_eip" {
  description = "Whether to allocate and associate an Elastic IP with the instance"
  type        = bool
  default     = true
}

variable "create_assets_bucket" {
  description = "Whether to create an optional S3 bucket for vehicle image / static assets backup"
  type        = bool
  default     = false
}
