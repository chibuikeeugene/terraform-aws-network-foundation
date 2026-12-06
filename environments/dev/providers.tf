# provider "aws" {
#   region  = var.region_name
#   profile = "terraform-profile"
#   default_tags {
#     tags = {
#       ManagedBy   = "Platform engineering team"
#       Project     = var.project_name
#       Purpose     = "Terraform AWS network infrastructure"
#       Environment = var.environment
#     }
#   }
# }

provider "aws" {
  region     = "us-east-1"
  access_key = "test"
  secret_key = "test"

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  s3_use_path_style           = true

  endpoints {
    ecs            = "http://localhost:4566"
    iam            = "http://localhost:4566"
    ec2            = "http://localhost:4566"
    ecr            = "http://localhost:4566"
    s3             = "http://localhost:4566"
  }

  default_tags {
    tags = {
      ManagedBy   = "Platform engineering team"
      Project     = var.project_name
      Purpose     = "Terraform AWS network infrastructure"
      Environment = var.environment
    }
  }
}