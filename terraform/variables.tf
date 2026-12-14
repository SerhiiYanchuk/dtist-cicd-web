variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-north-1"
}

variable "app_name" {
  description = "Application name: used for the Docker image, container and resource names"
  type        = string
  default     = "dtist-cicd-web"
}

variable "instance_type" {
  description = "EC2 instance type (Free Tier eligible)"
  type        = string
  default     = "t3.micro"
}

variable "ubuntu_version" {
  description = "Ubuntu LTS version for the AMI lookup"
  type        = string
  default     = "26.04"
}

variable "key_name" {
  description = "Name of an existing EC2 key pair for SSH access"
  type        = string
  default     = "dtist-cicd-web"
}

variable "dockerhub_username" {
  description = "Docker Hub user that owns the <app_name> image"
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "CIDR allowed to connect via SSH, e.g. 203.0.113.10/32"
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0))
    error_message = "ssh_allowed_cidr must be a valid CIDR block, e.g. 203.0.113.10/32."
  }
}
