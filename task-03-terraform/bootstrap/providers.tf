provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project            = "AWS-Cloud-Engineering"
      ManagedBy          = "Terraform"
      Purpose            = "RemoteState"
      DataClassification = "Confidential"
    }
  }
}