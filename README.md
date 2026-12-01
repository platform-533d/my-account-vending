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

## Onboarding a new account

Account Factory is not available here and creating an account in a registered OU does not
enrol it, so enrolment means resetting an OU's baseline. A reset re-runs every account in
that OU and re-creates their Control Tower email users, so new accounts are enrolled in the
empty `Onboarding` OU and then moved. Moving an enrolled account between registered OUs only
re-parents its Control Tower baseline (no StackSet deployments, no email users; tested
2026-12-01), so accounts already in the destination OU are never touched.

One step at a time, verifying each before the next:

1. Create the account with `parent_id = local.ou_ids["Onboarding"]`; `Onboarding` must be empty.
2. Reset the Onboarding OU's baseline and wait for `SUCCEEDED`:
   `aws controltower reset-enabled-baseline --enabled-baseline-identifier <Onboarding OU enabled baseline ARN>`
   (`aws controltower list-enabled-baselines` lists it).
3. Apply `my-org-governance`: assigns `AWSAdministratorAccess` (AWSControlTowerAdmins) and
   `ReadOnlyInvestigation` to the account.
4. Delete the Identity Center user Control Tower creates from the account email, and its
   direct `AWSAdministratorAccess` assignment; `MY-533d-Admin` is the only admin.
5. Change `parent_id` to the destination OU and apply. Check
   `aws controltower list-enabled-baselines --include-children` shows the account's
   `parentIdentifier` as the destination OU's baseline, `SUCCEEDED` and `IN_SYNC`.

Never move an account to the organization root: Control Tower starts un-enrolling it.

Any other reset of an OU's baseline re-creates the email users of every account in it, so
repeat step 4 for each of them. Resets also mark other accounts' Control Tower StackSet
instances `OUTDATED` in CloudFormation; resetting those OUs only moves the flag, so leave it
while `list-enabled-baselines --include-children` reports `SUCCEEDED`.
