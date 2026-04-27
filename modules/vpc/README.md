# VPC Module

## 📋 Overview

This module creates a Virtual Private Cloud (VPC) infrastructure with public and private subnets, Internet Gateway, NAT Gateway, and route tables.

---

## 🏗️ Resources Created

### **1. VPC (aws_vpc)**

**What it does**: Creates the main network container for all resources.

**Key Attributes**:
- `cidr_block`: IP address range (e.g., 10.0.0.0/16)

**Why**: Base network where all EC2, ALB, and subnets exist.

---

### **2. Internet Gateway (aws_internet_gateway)**

**What it does**: Allows public subnets to communicate with the internet.

**Key Attributes**:
- `vpc_id`: Associated VPC

**Why**: Routes 0.0.0.0/0 traffic from public subnets to internet.

---

### **3. Elastic IP (aws_eip)**

**What it does**: Provides a static public IP for NAT Gateway.

**Key Attributes**:
- `domain`: "vpc"

**Why**: NAT Gateway needs a fixed public IP that doesn't change on restart.

---

### **4. NAT Gateway (aws_nat_gateway)**

**What it does**: Allows private EC2 instances to make outbound internet requests.

**Key Attributes**:
- `allocation_id`: References Elastic IP
- `subnet_id`: Must be in public subnet

**Why**: EC2 in private subnets can download packages without exposing themselves.

---

### **5. Public Subnets (aws_subnet)**

**What it does**: Creates subnets with internet access.

**Key Attributes**:
- `cidr_block`: Subnet IP range (e.g., 10.0.1.0/24)
- `availability_zone`: AWS data center location
- `vpc_id` : Reference to create subnets in selected vpc
- `map_public_ip_on_launch`: true - Auto-assigns public IP to instances

**Why**: Hosts ALB (needs inbound internet traffic) and NAT Gateway.

---

### **6. Private Subnets (aws_subnet)**

**What it does**: Creates subnets without direct internet access.

**Key Attributes**:
- `cidr_block`: Subnet IP range (e.g., 10.0.10.0/24)
- `availability_zone`: AWS data center location
- `vpc_id` : Reference to create subnets in selected vpc

**Why**: Hosts EC2 instances (protected from direct internet attacks).

---

### **7. Public Route Table (aws_route_table + aws_route)**

**What it does**: Routes traffic from public subnets to Internet Gateway.

**Configuration**:
- **Destination**: 0.0.0.0/0 (all traffic)
- **Target**: Internet Gateway

**Why**: All outbound traffic from public subnets goes to internet.

---

### **8. Private Route Table (aws_route_table + aws_route)**

**What it does**: Routes traffic from private subnets to NAT Gateway.

**Configuration**:
- **Destination**: 0.0.0.0/0 (all traffic)
- **Target**: NAT Gateway

**Why**: All outbound traffic from private subnets goes through NAT (stays private).

---

### **9. Route Table Associations**

**What it does**: Links subnets to route tables.

**Why**: Determines which traffic rules apply to each subnet.

---

## 📥 Input Variables

| Variable | Type | Description | Example |
|----------|------|-------------|---------|
| `vpc_name` | string | Name of VPC | "Terraform-Module-VPC" |
| `vpc_cidr` | string | VPC IP range | "10.0.0.0/16" |
| `public_cidr_block` | list(string) | Public subnet IPs | ["10.0.1.0/24", "10.0.2.0/24"] |
| `private_cidr_block` | list(string) | Private subnet IPs | ["10.0.10.0/24", "10.0.20.0/24"] |
| `public_availability_zones` | list(string) | Public subnet AZs | ["us-east-2a", "us-east-2b"] |
| `private_availability_zones` | list(string) | Private subnet AZs | ["us-east-2a", "us-east-2b"] |

---

## 📤 Outputs

| Output | Description | Use |
|--------|-------------|-----|
| `vpc_id` | VPC ID | Reference in other modules |
| `public_subnets_ids` | List of public subnet IDs | Place ALB here |
| `private_subnets_ids` | List of private subnet IDs | Place EC2 here |

---

## 🔄 Network Flow

```
User Request (Internet)
    ↓
Public Subnets ← IGW → Internet
    ├── ALB (receives traffic)
    └── NAT Gateway (for EC2 outbound)
    ↓
Private Subnets ← NAT → Internet (outbound only)
    └── EC2 Instances (protected)
```

---

## 🔐 CIDR Block Planning

**VPC**: 10.0.0.0/16 (65,536 IPs)

**Public Subnets**:
- Subnet 1: 10.0.1.0/24 (256 IPs)
- Subnet 2: 10.0.2.0/24 (256 IPs)

**Private Subnets**:
- Subnet 1: 10.0.10.0/24 (256 IPs)
- Subnet 2: 10.0.20.0/24 (256 IPs)

---