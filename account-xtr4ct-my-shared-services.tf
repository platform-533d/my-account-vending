# CI/CD and the private ECR repositories for the LibreChat and Xtr4ct MCP Server images,
# pulled by customer spoke accounts.
resource "aws_organizations_account" "xtr4ct_my_shared_services" {
  name      = "xtr4ct-my-shared-services"
  email     = "my-aws+shared-services@533d.consulting"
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
