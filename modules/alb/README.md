# ALB (Application Load Balancer) Module

## 📋 Overview

This module creates an Application Load Balancer, target group, and listener to distribute traffic from internet to EC2 instances.

---

## 🔌 Resources Created

### **1. Application Load Balancer (aws_lb)**

**What it does**: Accepts inbound HTTP requests and distributes to healthy EC2 instances.

**Key Attributes**:
- `name`: ALB name
- `load_balancer_type`: "application" (Layer 7, understands HTTP)
- `internal`: false (publicly accessible)
- `security_groups`: Uses ALB security group
- `subnets`: Placed in public subnets

**Why**: Public endpoint for users to access your application.

---

### **2. Target Group (aws_lb_target_group)**

**What it does**: Defines where ALB sends traffic and monitors health.

**Key Attributes**:
- `port`: 80 (HTTP)
- `protocol`: "HTTP"
- `vpc_id`: VPC where EC2 instances exist
- `health_check`: Configuration to verify EC2 is healthy

**Why**: ALB needs to know which EC2 instances to send traffic to.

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
| `matcher` | "200-299" | HTTP 200-299 = healthy |

**Why**: ALB stops sending traffic to failed instances automatically.

---

### **4. ALB Listener (aws_lb_listener)**

**What it does**: Listens for incoming requests on port 80.

**Configuration**:
- `port`: 80
- `protocol`: "HTTP"
- `default_action`: Forward to target group

**Why**: Routes all port 80 traffic to EC2 instances via target group.

**🔴 CRITICAL**: Without listener, ALB won't forward any traffic!

---

## 📥 Input Variables

| Variable | Type | Description |
|----------|------|-------------|
| `alb_name` | string | Name of ALB |
| `public_subnets_ids` | list(string) | Public subnet IDs (ALB placement) |
| `vpc_id` | string | VPC ID (where target group exists) |
| `alb_sg_id` | string | ALB security group ID |
| `target_group_name` | string | Name of target group |

---

## 📤 Outputs

| Output | Description |
|--------|-------------|
| `alb_dns_name` | Public DNS to access ALB (e.g., `alb-123.us-east-2.elb.amazonaws.com`) |
| `alb_arn` | ALB Amazon Resource Name |
| `target_group_arn` | Target Group ARN (used by ASG) |

---

## 🔄 Request Flow

```
User Browser: http://alb-dns-name
    ↓
ALB Listener Port 80
    ↓
Target Group
    ↓
Health Check: GET / every 30s
    ↓
Healthy EC2 Instances
    ↓
Response with "Success! You are connected to: hostname"
```

---

## 🏥 Health Check Behavior

**Healthy Instance**:
```
ALB → GET / → EC2 → Apache responds HTTP 200
→ Instance is healthy → Receives traffic
```

**Unhealthy Instance**:
```
ALB → GET / → EC2 → No response (timeout)
→ 2 consecutive failures → Marked unhealthy
→ ALB stops sending traffic → ASG replaces it
```

---

## ⚠️ Common Issues

**Issue**: All instances show "Unhealthy"
- **Cause**: Apache not running, or path `/` doesn't exist
- **Fix**: Verify EC2 user_data executed successfully
- **Check**: SSH to EC2 and run `curl http://localhost/`

**Issue**: ALB shows 0 targets
- **Cause**: ASG not registering instances with target group
- **Fix**: Verify ASG has `target_group_arns = [target_group_arn]`

**Issue**: No response from ALB DNS
- **Cause**: Listener not configured or security group blocking traffic
- **Fix**: Verify listener forwards to target group, check security groups

---