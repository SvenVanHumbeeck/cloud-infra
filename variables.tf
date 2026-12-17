variable "aws_region" {
  type    = string
  default = "eu-west-1"
}

variable "bucket_name" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "ssh_password" {
  type      = string
  sensitive = true
}

variable "infra_repo_url" {
  type        = string
  description = "HTTPS URL of THIS repository (instances clone it to run Ansible)"
}

variable "infra_version" {
  type        = string
  description = "Branch or tag of this repo that Ansible runs from"
  default     = "main"
}

variable "app_repo_url" {
  type        = string
  description = "HTTPS URL of the application repository"
}

variable "app_version" {
  type        = string
  description = "Tag of the application repo to deploy (this is the link between infra and app)"
  default     = "v1.0.0"
}