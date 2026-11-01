# State stays in Malaysia: Malaysian management account, ap-southeast-5.
# Shares the my-org-governance state bucket (created by its bootstrap script) under its own key.
terraform {
  backend "s3" {
    bucket       = "my-org-governance-tfstate-277576839910"
    key          = "my-account-vending/terraform.tfstate"
    region       = "ap-southeast-5"
    encrypt      = true
    use_lockfile = true
  }
}
