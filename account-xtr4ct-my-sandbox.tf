# Created on 2026-11-01 with role_name AWSControlTowerExecution, which clashed with
# Control Tower's own role; role_name is ignored after creation.
resource "aws_organizations_account" "xtr4ct_my_sandbox" {
  name      = "xtr4ct-my-sandbox"
  email     = "my-aws+sandbox@533d.consulting"
  parent_id = local.ou_ids["Sandbox"]

  role_name                  = local.organizations_role_name
  iam_user_access_to_billing = "DENY"
  close_on_deletion          = false

  lifecycle {
    prevent_destroy = true

    # Organizations does not return these after creation.
    ignore_changes = [role_name, iam_user_access_to_billing]
  }
}
