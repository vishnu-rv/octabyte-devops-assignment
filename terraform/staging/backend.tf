terraform {
  backend "s3" {
    bucket         = "8byte-devops-tfstate-unique-2105"
    key            = "staging/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "8byte-devops-tflocks"
    encrypt        = true
  }
}

provider "aws" {
  region = var.aws_region
}
