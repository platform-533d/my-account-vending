resource "aws_organizations_account" "xtr4ct_my_sandbox" {
  name      = "xtr4ct-my-sandbox"
  email     = "my-aws+sandbox@533d.consulting"
  parent_id = local.ou_ids["Sandbox"]

  role_name                  = local.enrolment_role_name
  iam_user_access_to_billing = "DENY"
  close_on_deletion          = false

  lifecycle {
    prevent_destroy = true

    # Organizations does not return these after creation.
    ignore_changes = [role_name, iam_user_access_to_billing]
  }
}
