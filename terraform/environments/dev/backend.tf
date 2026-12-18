terraform {
  backend "s3" {
    bucket       = "xtreme1-terraform-state-968267516716-ap-south-1"
    key          = "xtreme1/dev/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
