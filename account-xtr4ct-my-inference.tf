# Shared GPU inference (vLLM behind LiteLLM Proxy), offered to customer spoke accounts
# through a PrivateLink endpoint service.
resource "aws_organizations_account" "xtr4ct_my_inference" {
  name      = "xtr4ct-my-inference"
  email     = "my-aws+inference@533d.consulting"
  parent_id = local.ou_ids["Infrastructure"]

  role_name                  = local.organizations_role_name
  iam_user_access_to_billing = "DENY"
  close_on_deletion          = false

  lifecycle {
    prevent_destroy = true

    # Organizations does not return these after creation.
    ignore_changes = [role_name, iam_user_access_to_billing]
  }
}
