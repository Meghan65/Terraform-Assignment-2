terraform {
  required_providers {
    aws = {
        source = "hashicorp/aws"
        version = "6.14.0"
    }
  }
  backend "s3" {
    bucket = "terraformstate1"          #bucket name
    key = "dev/dev-terraform.tfstate"   #folder/tfstate file name
    region = "ap-southeast-1"
  }
}
provider "aws" {
    region = "ap-southeast-1"
  
}
