
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "terraform-flask-express"
}

variable "admin_cidr" {
  description = "Your public IP in CIDR notation for SSH"
  type        = string
  default     = "0.0.0.0/0"
}
