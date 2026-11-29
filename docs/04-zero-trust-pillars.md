# Zero Trust Principles

| Principle | Demonstration | Planned target |
|---|---|---|
| Explicit verification | AWS identity-based deployment; no public application | Identity Center, MFA, session controls |
| Least privilege | Baseline avoids application permissions | Permission boundaries and scoped roles |
| Assume breach | Private network and flow logging | Separate accounts and route isolation |
| Continuous monitoring | CloudTrail, Flow Logs | GuardDuty/Security Hub aggregation and alerts |
| Minimize blast radius | No compute or public ingress in demo | Account isolation, SCP guardrails |

The baseline is a small proof-of-concept, not a complete production Zero Trust implementation.
