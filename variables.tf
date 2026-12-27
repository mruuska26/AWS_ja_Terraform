variable "aws_region" {
  type        = string
  default     = "us-east-1"
}
variable "instance_type" {
  type        = string
  default     = "t3.micro"
}
variable "project_name" {
  type        = string
  default     = "terraform-docker"
}
variable "app_port" {
  type        = number
  default     = 5000
}
variable "key_name" {
  type    = string
  default = "vockey"
}