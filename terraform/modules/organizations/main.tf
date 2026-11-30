# =============================================================================
# Module: organizations  (Management account)
# =============================================================================
# - Manages the existing AWS Organization (import it first, see the deployment guide)
# - Creates the OUs: Security, Infrastructure, Workload
# - Creates four SCPs and attaches every SCP to every OU
#
# Accounts are created manually (bootstrapping) and moved into the OUs in the
# console. Terraform manages everything INSIDE the accounts.
#
# SCPs never apply to the Management account. That is why it runs no workloads.
# =============================================================================

resource "aws_organizations_organization" "this" {
  feature_set = "ALL"

  # IMPORTANT: Terraform treats this list as the complete list. If your org has
  # other services enabled, add them here or the next apply will disable them.
  # Check with: aws organizations list-aws-service-access-for-organization
  aws_service_access_principals = [
    "access-analyzer.amazonaws.com",
    "account.amazonaws.com",
    "cloudtrail.amazonaws.com",
    "guardduty.amazonaws.com",
    "ram.amazonaws.com",
    "securityhub.amazonaws.com",
    "sso.amazonaws.com",
  ]

  enabled_policy_types = ["SERVICE_CONTROL_POLICY"]
}

locals {
  root_id = aws_organizations_organization.this.roots[0].id

  ou_names = toset(["Security", "Infrastructure", "Workload"])

  # Annotated policy files live in /policies/scps. Their "_comment", "_purpose"
  # ... keys are documentation only: AWS rejects unknown top-level policy
  # elements, so every key starting with "_" is stripped before upload.
  scp_documents = {
    "deny-root-usage"         = jsondecode(file("${path.module}/../../../policies/scps/deny-root-usage.json"))
    "deny-disable-cloudtrail" = jsondecode(file("${path.module}/../../../policies/scps/deny-disable-cloudtrail.json"))
    "enforce-imdsv2"          = jsondecode(file("${path.module}/../../../policies/scps/enforce-imdsv2.json"))
  }

  scp_content = merge(
    {
      for name, doc in local.scp_documents :
      name => jsonencode({ for key, value in doc : key => value if !startswith(key, "_") })
    },
    {
      # Rendered from var.allowed_regions so the variable is the single source of truth.
      # (policies/scps/deny-region-restriction.json is a reference copy.)
      "deny-region-restriction" = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Sid    = "DenyNonApprovedRegions"
            Effect = "Deny"
            NotAction = [
              "iam:*",
              "sts:*",
              "s3:*",
              "cloudfront:*",
              "route53:*",
              "support:*",
              "organizations:*",
              "account:*",
            ]
            Resource = "*"
            Condition = {
              StringNotEquals = {
                "aws:RequestedRegion" = var.allowed_regions
              }
            }
          }
        ]
      })
    }
  )

  scp_descriptions = {
    "deny-root-usage"         = "Deny every API call made with root credentials in member accounts"
    "deny-disable-cloudtrail" = "Deny deleting, stopping or modifying CloudTrail"
    "enforce-imdsv2"          = "Deny EC2 launches and changes that allow IMDSv1"
    "deny-region-restriction" = "Deny regional services outside the approved regions"
  }
}

resource "aws_organizations_organizational_unit" "this" {
  for_each = local.ou_names

  name      = each.value
  parent_id = local.root_id
}

resource "aws_organizations_policy" "scp" {
  for_each = local.scp_content

  name        = "ZT-${each.key}"
  description = local.scp_descriptions[each.key]
  type        = "SERVICE_CONTROL_POLICY"
  content     = each.value

  depends_on = [aws_organizations_organization.this]
}

# Every guardrail on every OU. A new account moved into an OU inherits all four.
resource "aws_organizations_policy_attachment" "scp" {
  for_each = {
    for pair in setproduct(keys(local.scp_content), tolist(local.ou_names)) :
    "${pair[0]}/${pair[1]}" => { policy = pair[0], ou = pair[1] }
  }

  policy_id = aws_organizations_policy.scp[each.value.policy].id
  target_id = aws_organizations_organizational_unit.this[each.value.ou].id
}
  policy_id = each.value.scp_id
  target_id = each.value.ou_id
}
