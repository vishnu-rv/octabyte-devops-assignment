variable "aws_region" {
  default = "ap-south-1"
}

variable "project_name" {
  default = "octabyte-devops"
}

variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

variable "instance_type" {
  default = "t3.micro"
}

variable "docker_image" {
  default = "nginxdemos/hello:latest"
}
