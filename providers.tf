# Accounts for the Malaysian organization, created from its Management account.
# Credentials come from the environment (AWS_PROFILE=my-adm-mgmt locally).
provider "aws" {
  region              = "ap-southeast-5"
  allowed_account_ids = ["277576839910"]

  default_tags {
    tags = {
      ManagedBy = "Terraform"
      Repo      = "my-account-vending"
    }
  }
}
