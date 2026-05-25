# AWS VPC Peering Architecture

Two separate AWS VPCs that can talk to each other using private IPs — without going through the internet.
Set up using VPC Peering, route tables, and security groups. Fully automated with Bash and AWS CLI.

![AWS VPC](https://img.shields.io/badge/AWS-VPC%20Peering-orange?logo=amazon-aws)
![Bash](https://img.shields.io/badge/Shell-Bash-green)
![Status](https://img.shields.io/badge/Status-Complete-brightgreen)

---

## What This Project Does

- Creates two separate VPCs with different IP ranges (so they don't clash)
- Connects them using AWS VPC Peering
- Updates route tables in BOTH VPCs so traffic can flow both ways
- Sets up security groups to allow only ICMP (ping) and SSH between the two VPCs
- Tests the connection by pinging from EC2 in VPC-A to EC2 in VPC-B using private IPs

---

## Architecture

![Architecture Diagram](screenshots/architecture.png)

**Key idea:** VPC-A (10.0.0.0/16) and VPC-B (10.1.0.0/16) are completely isolated.
After peering, the EC2 in VPC-A can reach the EC2 in VPC-B using its private IP — no internet needed.

---

## Screenshots

### Ping Test — Private IP Communication Working
![Ping Test](screenshots/ping-test.png)

---

## Technologies Used

| Tool | What it does in this project |
|------|------------------------------|
| AWS VPC | Creates two isolated networks |
| VPC Peering | Connects the two VPCs privately |
| EC2 | One test server in each VPC |
| Route Tables | Tells traffic where to go |
| Security Groups | Controls what traffic is allowed |
| AWS CLI + Bash | Automates everything |

---

## Folder Structure

```
aws-vpc-peering-architecture/
│
├── scripts/
│   ├── create-vpcs.sh        ← Creates VPC-A and VPC-B with subnets
│   ├── create-peering.sh     ← Creates peering + adds routes to both VPCs
│   ├── launch-instances.sh   ← Launches one EC2 in each VPC
│   ├── test-connectivity.sh  ← Pings VPC-B from VPC-A to verify
│   └── cleanup.sh            ← Deletes everything
│
├── configs/
│   └── security-groups.json  ← Security group rules reference
│
├── screenshots/
│   ├── architecture.png
│   └── ping-test.png
│
└── README.md
```

---

## How to Run

### Step 1 — Set up AWS CLI
```bash
aws configure
# Region: ap-south-1
```

### Step 2 — Clone the repo
```bash
git clone https://github.com/pranavmahajan/aws-vpc-peering-architecture.git
cd aws-vpc-peering-architecture
```

### Step 3 — Make scripts runnable
```bash
chmod +x scripts/*.sh
```

### Step 4 — Run in order
```bash
./scripts/create-vpcs.sh
./scripts/create-peering.sh
./scripts/launch-instances.sh
./scripts/test-connectivity.sh
```

### Step 5 — Clean up
```bash
./scripts/cleanup.sh
```

---

## Simple Commands Reference

```bash
# See all your VPCs
aws ec2 describe-vpcs --output table

# See VPC peering connections
aws ec2 describe-vpc-peering-connections --output table

# See route tables
aws ec2 describe-route-tables --output table

# Check EC2 instances
aws ec2 describe-instances --query 'Reservations[*].Instances[*].[InstanceId,PrivateIpAddress,State.Name]' --output table

# Test ping manually (SSH into Instance A first)
ssh -i your-key.pem ec2-user@<instance-a-public-ip>
ping -c 4 10.1.1.10

# Delete a peering connection
aws ec2 delete-vpc-peering-connection --vpc-peering-connection-id pcx-xxxxxxxx
```

---

## Important Things to Know

- VPC CIDRs must NOT overlap — that is why VPC-A uses 10.0.0.0/16 and VPC-B uses 10.1.0.0/16
- Routes must be added in BOTH VPCs — adding only on one side will not work
- VPC peering is NOT transitive — if A is peered with B and B is peered with C, A cannot reach C
- Security groups must allow traffic from the other VPC's CIDR block

---

## What I Learned

- How VPC peering connects two isolated networks without the internet
- Why route tables need to be updated on both sides
- The difference between public and private IP communication
- How security groups work as a firewall at the instance level
- How to verify network connectivity using ping and SSH

---

## Author

**Pranav Mahajan** — Computer Engineering Student (TE), SSBT College  
[LinkedIn](https://linkedin.com/in/pranavmahajan) • [GitHub](https://github.com/pranavmahajan)
