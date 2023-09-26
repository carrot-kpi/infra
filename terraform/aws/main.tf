terraform {
  required_providers {
    aws = {
      version = ">= 4.65"
    }
  }
}

resource "aws_s3_bucket" "backups" {
  bucket_prefix = "carrot-backups"
}
