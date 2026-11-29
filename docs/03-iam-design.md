# IAM Design

The Terraform baseline does not create IAM users or application roles. Deploy using an existing least-privilege IAM role or AWS IAM Identity Center session. Prefer temporary credentials, MFA, and scoped deployment permissions.

## Target design

- IAM Identity Center for human authentication and permission sets
- Cross-account roles with constrained trust and session duration
- Workload permission boundaries where role creation is delegated
- SCPs to restrict organization-wide maximum permissions
- No long-lived IAM user access keys for humans

Policy examples under `policies/` are reference artifacts and should be validated against the intended account/OU before use.
