# my-account-vending

Creates and tracks the accounts of the 533d **Malaysian** AWS organization, from its
Management account (`277576839910`) in `ap-southeast-5`.

Account Factory is not available in `ap-southeast-5`, so accounts are created with
Organizations directly into an OU registered with Control Tower (see `my-org-governance`).
The OU's SCPs (region deny, residency guardrails) apply as soon as the account is in it.

- State holds administrative metadata only (account names, emails, OUs) and lives in
  `s3://my-org-governance-tfstate-277576839910/my-account-vending/terraform.tfstate`.
- Account baselines and workloads are **not** managed here.

## Usage

```bash
aws sso login --sso-session my-533d-admin
AWS_PROFILE=my-adm-mgmt terraform init
AWS_PROFILE=my-adm-mgmt terraform plan
```

## Rules

- Every account resource carries `lifecycle { prevent_destroy = true }` and
  `close_on_deletion = false`; closing an account is a deliberate, manual step.
- Only create accounts in OUs registered with Control Tower, so they are enrolled and governed.
- Changing `parent_id` moves the account to another OU and changes the controls it is under.
- Never set `role_name` to `AWSControlTowerExecution`: Control Tower creates that role itself
  during enrolment, and a pre-existing one makes the enrolment stack fail.

## After creating an account

Auto-enrolment did not react to account creation (2026-11-01), so enrol explicitly, one step at a time:

1. Re-register the OU so Control Tower enrols the new account, and wait for `SUCCEEDED`:
   `aws controltower reset-enabled-baseline --enabled-baseline-identifier <OU enabled baseline ARN>`
   (`aws controltower list-enabled-baselines` lists it).
2. Apply `my-org-governance`: assigns `AWSAdministratorAccess` (AWSControlTowerAdmins) and
   `ReadOnlyInvestigation` to the account.
3. Delete the Identity Center user Control Tower creates from the account email, and its
   direct `AWSAdministratorAccess` assignment; `MY-533d-Admin` is the only admin.
