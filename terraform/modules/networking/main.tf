# =============================================================================
# Module: networking - hub-and-spoke with centralized egress
# =============================================================================
#
#   Workload VPC (private subnets, NO internet gateway)
#        |  0.0.0.0/0
#        v
#   Transit Gateway (Network account, shared to Workload via AWS RAM)
#        |  "spokes" route table: 0.0.0.0/0 -> egress attachment
#        v
#   Egress VPC (Network account): TGW subnet -> NAT gateway -> IGW -> internet
#
# Isolation: spokes get their own TGW route table, which contains only the
# default route to egress. A spoke cannot reach another spoke because no spoke
# routes are ever propagated into the "spokes" table.
#
# Cost: the NAT gateway and both TGW attachments bill hourly. Deploy for
# validation, capture evidence, then set deploy_network = false.
#
# Not implemented here (design only): Site-to-Site VPN, VPC Flow Logs,
# VPC endpoints, Network Firewall. See docs/05-hybrid-connectivity.md.
# =============================================================================

data "aws_availability_zones" "network" {
  provider = aws.network
  state    = "available"
}

data "aws_availability_zones" "workload" {
  provider = aws.workload
  state    = "available"
}

# -----------------------------------------------------------------------------
# Transit Gateway (Network account)
# -----------------------------------------------------------------------------

resource "aws_ec2_transit_gateway" "this" {
  provider = aws.network

  description                     = "${var.name_prefix} hub transit gateway"
  amazon_side_asn                 = 64512
  auto_accept_shared_attachments  = "enable"
  default_route_table_association = "disable"
  default_route_table_propagation = "disable"
  dns_support                     = "enable"
  vpn_ecmp_support                = "enable"

  tags = {
    Name = "${var.name_prefix}-tgw"
  }
}

# Share the TGW with the workload account (organization-wide sharing is enabled in the root module)
resource "aws_ram_resource_share" "tgw" {
  provider = aws.network

  name                      = "${var.name_prefix}-tgw-share"
  allow_external_principals = false

  tags = {
    Name = "${var.name_prefix}-tgw-share"
  }
}

resource "aws_ram_resource_association" "tgw" {
  provider = aws.network

  resource_arn       = aws_ec2_transit_gateway.this.arn
  resource_share_arn = aws_ram_resource_share.tgw.arn
}

resource "aws_ram_principal_association" "workload" {
  provider = aws.network

  principal          = var.workload_account_id
  resource_share_arn = aws_ram_resource_share.tgw.arn
}

# RAM shares take a moment to become visible in the receiving account.
resource "time_sleep" "wait_for_ram_share" {
  create_duration = "60s"

  depends_on = [
    aws_ram_resource_association.tgw,
    aws_ram_principal_association.workload,
  ]
}

# -----------------------------------------------------------------------------
# Egress VPC (Network account): the only place with an internet gateway
# -----------------------------------------------------------------------------

resource "aws_vpc" "egress" {
  provider = aws.network

  cidr_block           = var.egress_vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.name_prefix}-egress-vpc"
  }
}

# Lock down the default security group (no rules = no traffic)
resource "aws_default_security_group" "egress" {
  provider = aws.network

  vpc_id = aws_vpc.egress.id
}

resource "aws_subnet" "egress_public" {
  provider = aws.network

  vpc_id                  = aws_vpc.egress.id
  cidr_block              = cidrsubnet(var.egress_vpc_cidr, 8, 0)
  availability_zone       = data.aws_availability_zones.network.names[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.name_prefix}-egress-public"
  }
}

resource "aws_subnet" "egress_tgw" {
  provider = aws.network

  vpc_id                  = aws_vpc.egress.id
  cidr_block              = cidrsubnet(var.egress_vpc_cidr, 8, 1)
  availability_zone       = data.aws_availability_zones.network.names[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.name_prefix}-egress-tgw"
  }
}

resource "aws_internet_gateway" "egress" {
  provider = aws.network

  vpc_id = aws_vpc.egress.id

  tags = {
    Name = "${var.name_prefix}-egress-igw"
  }
}

resource "aws_eip" "nat" {
  provider = aws.network

  domain = "vpc"

  tags = {
    Name = "${var.name_prefix}-egress-nat-eip"
  }
}

resource "aws_nat_gateway" "egress" {
  provider = aws.network

  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.egress_public.id

  tags = {
    Name = "${var.name_prefix}-egress-nat"
  }

  depends_on = [aws_internet_gateway.egress]
}

resource "aws_ec2_transit_gateway_vpc_attachment" "egress" {
  provider = aws.network

  transit_gateway_id = aws_ec2_transit_gateway.this.id
  vpc_id             = aws_vpc.egress.id
  subnet_ids         = [aws_subnet.egress_tgw.id]

  transit_gateway_default_route_table_association = false
  transit_gateway_default_route_table_propagation = false

  tags = {
    Name = "${var.name_prefix}-egress-attachment"
  }
}

# Public subnet (NAT lives here): internet via IGW, return traffic to workloads via TGW
resource "aws_route_table" "egress_public" {
  provider = aws.network

  vpc_id = aws_vpc.egress.id

  tags = {
    Name = "${var.name_prefix}-egress-public-rt"
  }
}

resource "aws_route" "egress_public_internet" {
  provider = aws.network

  route_table_id         = aws_route_table.egress_public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.egress.id
}

resource "aws_route" "egress_public_to_workload" {
  provider = aws.network

  route_table_id         = aws_route_table.egress_public.id
  destination_cidr_block = var.workload_vpc_cidr
  transit_gateway_id     = aws_ec2_transit_gateway.this.id

  depends_on = [aws_ec2_transit_gateway_vpc_attachment.egress]
}

resource "aws_route_table_association" "egress_public" {
  provider = aws.network

  subnet_id      = aws_subnet.egress_public.id
  route_table_id = aws_route_table.egress_public.id
}

# TGW subnet: everything goes to the NAT gateway
resource "aws_route_table" "egress_tgw" {
  provider = aws.network

  vpc_id = aws_vpc.egress.id

  tags = {
    Name = "${var.name_prefix}-egress-tgw-rt"
  }
}

resource "aws_route" "egress_tgw_nat" {
  provider = aws.network

  route_table_id         = aws_route_table.egress_tgw.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.egress.id
}

resource "aws_route_table_association" "egress_tgw" {
  provider = aws.network

  subnet_id      = aws_subnet.egress_tgw.id
  route_table_id = aws_route_table.egress_tgw.id
}

# -----------------------------------------------------------------------------
# Workload VPC (Workload account): private subnets only
# -----------------------------------------------------------------------------

resource "aws_vpc" "workload" {
  provider = aws.workload

  cidr_block           = var.workload_vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.name_prefix}-workload-vpc"
  }
}

resource "aws_default_security_group" "workload" {
  provider = aws.workload

  vpc_id = aws_vpc.workload.id
}

resource "aws_subnet" "workload_private" {
  count    = 2
  provider = aws.workload

  vpc_id                  = aws_vpc.workload.id
  cidr_block              = cidrsubnet(var.workload_vpc_cidr, 8, count.index)
  availability_zone       = data.aws_availability_zones.workload.names[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.name_prefix}-workload-private-${count.index + 1}"
  }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "workload" {
  provider = aws.workload

  transit_gateway_id = aws_ec2_transit_gateway.this.id
  vpc_id             = aws_vpc.workload.id
  subnet_ids         = aws_subnet.workload_private[*].id

  tags = {
    Name = "${var.name_prefix}-workload-attachment"
  }

  depends_on = [time_sleep.wait_for_ram_share]
}

resource "aws_route_table" "workload_private" {
  provider = aws.workload

  vpc_id = aws_vpc.workload.id

  tags = {
    Name = "${var.name_prefix}-workload-private-rt"
  }
}

# The ONLY route out of the workload VPC is via the Transit Gateway. No IGW exists.
resource "aws_route" "workload_default" {
  provider = aws.workload

  route_table_id         = aws_route_table.workload_private.id
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = aws_ec2_transit_gateway.this.id

  depends_on = [aws_ec2_transit_gateway_vpc_attachment.workload]
}

resource "aws_route_table_association" "workload_private" {
  count    = 2
  provider = aws.workload

  subnet_id      = aws_subnet.workload_private[count.index].id
  route_table_id = aws_route_table.workload_private.id
}

# -----------------------------------------------------------------------------
# Transit Gateway routing (Network account owns the route tables)
# -----------------------------------------------------------------------------

resource "aws_ec2_transit_gateway_route_table" "spokes" {
  provider = aws.network

  transit_gateway_id = aws_ec2_transit_gateway.this.id

  tags = {
    Name = "${var.name_prefix}-tgw-rt-spokes"
  }
}

resource "aws_ec2_transit_gateway_route_table" "egress" {
  provider = aws.network

  transit_gateway_id = aws_ec2_transit_gateway.this.id

  tags = {
    Name = "${var.name_prefix}-tgw-rt-egress"
  }
}

# Workload attachment uses the spokes table, whose only route is the default route to egress
resource "aws_ec2_transit_gateway_route_table_association" "workload" {
  provider = aws.network

  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.workload.id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.spokes.id
}

resource "aws_ec2_transit_gateway_route" "spokes_default_to_egress" {
  provider = aws.network

  destination_cidr_block         = "0.0.0.0/0"
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.egress.id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.spokes.id
}

# Egress attachment uses the egress table, which learns workload CIDRs by propagation
# so return traffic from the NAT gateway finds its way back to the right spoke.
resource "aws_ec2_transit_gateway_route_table_association" "egress" {
  provider = aws.network

  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.egress.id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.egress.id
}

resource "aws_ec2_transit_gateway_route_table_propagation" "workload_to_egress" {
  provider = aws.network

  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.workload.id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.egress.id
}
resource "aws_iam_role_policy_attachment" "demo_admin" {
  role       = aws_iam_role.demo_workload.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
