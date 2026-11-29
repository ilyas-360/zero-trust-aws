# Hybrid Connectivity — Target Design

The proposed hybrid architecture uses an on-premises lab/customer gateway and AWS Site-to-Site VPN terminating at a Transit Gateway in the Network account. The baseline Terraform does **not** deploy VPN, Customer Gateway, Transit Gateway, BGP, or on-premises routes.

## Future implementation checklist

- [ ] Define lab CIDRs and ensure no overlap
- [ ] Build Customer Gateway configuration and secure tunnel
- [ ] Deploy TGW and VPN attachment in the Network account
- [ ] Create explicit TGW route tables and associations
- [ ] Advertise only approved routes
- [ ] Enable Flow Logs and validate bidirectional connectivity
- [ ] Test isolation: on-prem cannot reach Logging/Security management interfaces
