# Security Group Module

## 📋 Overview

This module creates security groups for ALB and EC2 instances with ingress/egress rules to control traffic flow.

---

## 🔒 Resources Created

### **1. ALB Security Group (aws_security_group)**

**What it does**: Controls traffic allowed to reach the ALB.

**Why**: Public-facing component needs to accept internet traffic.

---


### **2. ALB Ingress Rule (aws_vpc_security_group_ingress_rule)**

**Configuration**:
- **Ports**: 80 (HTTP) and 443 (HTTPS)
- **Protocol**: TCP
- **Source**: 0.0.0.0/0 (anywhere)

**What it does**: Allows internet traffic to reach the ALB on both HTTP and HTTPS.

**Why**: Module creates an HTTP listener (redirects to HTTPS) and an HTTPS listener; ALB must accept both ports so browsers can connect and be redirected to TLS.

---


### **3. ALB Egress Rule (aws_vpc_security_group_egress_rule)**

**Configuration**:
- **Port**: 80 (HTTP)
- **Protocol**: TCP
- **Destination**: EC2 Security Group

**What it does**: Allows ALB to forward traffic to EC2 instances on port 80 (target group port).

**Why**: Even when ALB receives HTTPS, it terminates TLS and forwards plain HTTP to targets on port 80 (module target group uses port 80).

---

### **4. EC2 Security Group (aws_security_group)**

**What it does**: Controls traffic allowed to reach EC2 instances.

**Why**: Private instances should only accept from ALB (principle of least privilege).

---


### **5. EC2 Ingress Rule (aws_vpc_security_group_ingress_rule)**

**Configuration**:
- **Port**: 80 (HTTP)
- **Protocol**: TCP
- **Source**: ALB Security Group

**What it does**: Allows only ALB to send HTTP traffic to EC2 instances (ALB forwards to port 80).

**Why**: Keeps EC2 instances private and only reachable via the ALB (least privilege). The module intentionally does not open port 443 on EC2 because TLS is terminated at the ALB.

**🔴 CRITICAL**: Without this, ALB cannot reach EC2!

---

### **6. EC2 Egress Rule (aws_vpc_security_group_egress_rule)**

**Configuration**:
- **Port**: 0-65535 (all ports)
- **Protocol**: -1 (all protocols)
- **Destination**: 0.0.0.0/0 (anywhere)

**What it does**: Allows EC2 to make outbound requests.

**Why**: EC2 needs to download packages via NAT Gateway during setup.

---

## 📥 Input Variables

| Variable | Type | Description |
|----------|------|-------------|
| `vpc_id` | string | VPC ID where SGs are created |
| `vpc_name` | string | VPC name (for naming SGs) |

---

## 📤 Outputs

| Output | Description |
|--------|-------------|
| `alb_sg_id` | ALB security group ID |
| `ec2_sg_id` | EC2 security group ID |

---

## 🔄 Traffic Flow

```
Internet User (Port 80)
    ↓
ALB SG Ingress: 0.0.0.0/0 ✓
    ↓
ALB Egress to EC2 SG: Port 80 ✓
    ↓
EC2 SG Ingress from ALB SG: Port 80 ✓
    ↓
EC2 Instance (Apache listens on port 80)
    ↓
EC2 SG Egress: any destination ✓ (response goes back)
```

---

## 🔐 Security Rules Summary

| Direction | Source | Destination | Port | Allow | Purpose |
|-----------|--------|-------------|------|-------|---------|
| Ingress | 0.0.0.0/0 | ALB SG | 80 | ✓ | Internet → ALB |
| Egress | ALB SG | EC2 SG | 80 | ✓ | ALB → EC2 |
| Ingress | ALB SG | EC2 SG | 80 | ✓ | ALB → EC2 |
| Egress | EC2 SG | 0.0.0.0/0 | All | ✓ | EC2 → Internet (via NAT) |

---