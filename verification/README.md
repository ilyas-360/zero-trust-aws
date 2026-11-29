# Evidence Capture Checklist

Capture authentic screenshots only after the relevant resource/control exists in your account. Do not upload simulated console screens, fabricated results, credentials, secret values, or full account identifiers.

## Suggested evidence set

| Filename | Capture | Claim it supports | Status |
|---|---|---|---|
| 01-architecture.png | Architecture diagram; highlight deployed vs target | Design clarity | To capture/create |
| 02-vpc-subnets.png | VPC console showing VPC and two private subnets | Private network baseline | Not captured |
| 03-route-tables.png | Route table entries, no internet default route | No internet egress in demo | Not captured |
| 04-flow-logs.png | VPC Flow Logs and CloudWatch destination | Network visibility | Not captured |
| 05-cloudtrail.png | Trail settings, multi-region, management events | Audit trail config | Not captured |
| 06-log-bucket.png | S3 public-access block, versioning, encryption | Log storage protections | Not captured |
| 07-terraform-validate.png | Terminal showing fmt/init/validate success | IaC validation | Not captured |
| 08-guardduty.png | Detector status only if enabled | Threat detection enabled | Optional |
| 09-securityhub.png | Security Hub status/standard if enabled | Security posture service enabled | Optional |

## Screenshot capture instructions

1. Use your own AWS console and project deployment.
2. Make sure the AWS region shown matches your deployment.
3. Redact account IDs if desired; never expose keys, tokens, or personal information.
4. Capture one screen per proof item. Avoid clutter and tiny text.
5. Save files using the names above into `verification/screenshots/`.
6. Update the status table with the actual result/date. If not deployed, keep status as not captured/not deployed.

## Results record

Use `security-validation.md` to record each test's date, command or console path, expected result, actual result, and evidence filename.
