variable "instance_type" {
  description = "The type of instance to create"
  type        = string
  default     = "t3.micro"
}


variable "instance_name" {
  description = "The name of the EC2 instance"
  type        = string
  default     = "KOPS"
}



variable "common_tags" {
  description = "Common tags"
  type        = map(string)

  default = {
    ManagedBy = "Terraform"
    Owner     = "DevOps"
  }
}
