# Account Factory (Service Catalog) is not available in ap-southeast-5. Accounts are
# created with Organizations directly into an OU registered with Control Tower, which
# enrols them automatically (landing zone auto-enrolment). The OU must be registered
# in my-org-governance first.

data "aws_organizations_organization" "this" {}

data "aws_organizations_organizational_units" "root" {
  parent_id = data.aws_organizations_organization.this.roots[0].id
}

locals {
  ou_ids = { for ou in data.aws_organizations_organizational_units.root.children : ou.name => ou.id }

  # Control Tower creates AWSControlTowerExecution itself when it enrols the account,
  # so Organizations must not create a role with that name (the enrolment stack then
  # fails with "already exists"). Organizations' default role is used instead.
  organizations_role_name = "OrganizationAccountAccessRole"
}
