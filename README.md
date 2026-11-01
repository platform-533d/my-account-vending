# my-account-vending

Creates and tracks the accounts of the 533d **Malaysian** AWS organization, from its
Management account (`277576839910`) in `ap-southeast-5`.

Account Factory is not available in `ap-southeast-5`, so accounts are created with
Organizations directly into an OU registered with Control Tower (see `my-org-governance`).
Control Tower enrols them automatically, applying its baseline, region deny and the
residency guardrails of that OU.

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
- After a new account appears, apply `my-org-governance` so the read-only user is assigned to it.
