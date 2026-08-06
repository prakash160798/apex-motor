terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Optional remote state backend — uncomment and configure to use an S3
  # backend with state locking via DynamoDB in a real production setup.
  #
  # backend "s3" {
  #   bucket         = "apex-motors-tfstate"
  #   key            = "apex-motors/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-locks"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region
}
