# ALB (Application Load Balancer) Module

## 📋 Overview

This module creates an Application Load Balancer, a target group, and listeners (HTTP → redirect to HTTPS and HTTPS listener) to distribute traffic from the internet to EC2 instances.

---

## 🔌 Resources Created

### **1. Application Load Balancer (aws_lb)**

**What it does**: Accepts inbound requests (HTTP/HTTPS) and distributes them to healthy EC2 instances.

**Key Attributes**:
- `name`: ALB name
- `load_balancer_type`: "application" (Layer 7)
- `internal`: false (public)
- `security_groups`: Uses ALB security group
- `subnets`: Placed in public subnets

**Why**: Provides a single public endpoint for users to access your service.

---

### **2. Target Group (aws_lb_target_group)**

**What it does**: Defines where the ALB sends traffic and how to check instance health.

**Key Attributes**:
- `port`: 80 (ALB forwards to instances on port 80)
- `protocol`: "HTTP"
- `vpc_id`: VPC where EC2 instances live
- `health_check`: Configuration to verify EC2 is healthy
- `target type` : Defines the type of target group

**Why**: ALB needs a target group to register instances and route traffic.

---

### **3. Health Check Configuration**

**What it does**: Periodically checks if EC2 instances are responding.

**Configuration**:
| Parameter | Value | Purpose |
|-----------|-------|---------|
| `healthy_threshold` | 2 | 2 successful checks = mark healthy |
| `unhealthy_threshold` | 2 | 2 failed checks = mark unhealthy |
| `timeout` | 5s | Wait 5 seconds for response |
| `interval` | 30s | Check every 30 seconds |
| `path` | "/" | Check root path (homepage) |
| `matcher` | "200" | HTTP 200 = healthy (module uses exact 200 matcher) |

**Why**: ALB stops sending traffic to failed instances automatically.

---

### **4. ALB Listeners (aws_lb_listener)**

This module creates two listeners:
- **HTTP (port 80)**: configured to redirect all requests to HTTPS (port 443) with HTTP 301.
- **HTTPS (port 443)**: TLS listener that uses the supplied certificate ARN and forwards to the target group on port 80.

**Key points**:
- HTTP listener performs a redirect → ensures all traffic is encrypted by default.
- HTTPS listener requires `certificate_arn` and uses `ssl_policy = "ELBSecurityPolicy-TLS13-1-2-2021-06"`.

**Why**: Redirecting HTTP → HTTPS provides secure connections; the HTTPS listener terminates TLS using the provided certificate.

---

## 📥 Input Variables (required)

Below are the variables declared in `variables.tf` that are required by the module and why they exist. (Tags and cosmetic names are omitted.)

| Variable | Type | Purpose |
|----------|------|---------|
| `alb_name` | string | Name used for the ALB resource (human-friendly identifier). |
| `public_subnets_ids` | list(string) | Subnets where the ALB is placed (must be public so ALB can be internet-facing). |
| `vpc_id` | string | VPC where the target group and instances live (used by target group health checks). |
| `alb_sg_id` | string | Security group ID attached to the ALB (controls allowed inbound ports). |
| `target_group_name` | string | Name for the target group that the ALB forwards to. |
| `certificate_arn` | string | ARN of the ACM certificate used by the HTTPS listener (required for TLS termination). |
| `domain_name` | string | Declared in `variables.tf` but not referenced by the module resources — kept as an input if you plan to use it for DNS record creation or host-based rules elsewhere. |

> Note: `certificate_arn` is required because the HTTPS listener cannot be created without a certificate. If you do not intend to use HTTPS, remove the listener or pass a valid certificate ARN.

---

## 📤 Outputs

| Output | Description |
|--------|-------------|
| `alb_dns_name` | Public DNS name to access the ALB (e.g., `alb-123.us-east-2.elb.amazonaws.com`) |
| `alb_arn` | ALB Amazon Resource Name |
| `target_group_arn` | Target Group ARN (used by ASG or other modules) |

---

## 🔄 Request Flow (with HTTPS)

```
User Browser: http://alb-dns-name
    ↓
ALB Listener Port 80 (HTTP) — redirects (301) → https://alb-dns-name
    ↓
ALB Listener Port 443 (HTTPS) — TLS terminates using `certificate_arn`
    ↓
Forwarded to Target Group (port 80)
    ↓
Health Check: GET / every 30s (expects HTTP 200)
    ↓
Healthy EC2 Instances
    ↓
Response
```

---