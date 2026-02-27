# Cloud-1 project main configuration
# Variables for deployment configuration
variable "instance_count" {
  type        = number
  description = "Number of EC2 instances to create"
  default     = 1
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type"
  default     = "t3.micro"
}

variable "environment" {
  type        = string
  description = "Environment name"
  default     = "cloud1"
}

variable "ansible_user" {
  type    = string
  default = "ubuntu"
}

# Output the EC2 instance IPs for Ansible inventory
output "ec2_instance_ips" {
  value       = aws_instance.cloud1[*].public_ip
  description = "Public IPs of EC2 instances"
}

output "ec2_instance_ids" {
  value       = aws_instance.cloud1[*].id
  description = "IDs of EC2 instances"
}
