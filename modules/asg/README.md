# Auto Scaling Group (ASG) Module

## 📋 Overview

This module creates a Launch Template and Auto Scaling Group to manage EC2 instances automatically, with scaling and self-healing capabilities.

---

## 🚀 Resources Created

### **1. Launch Template (aws_launch_template)**

**What it does**: Defines blueprint for creating identical EC2 instances.

**Key Attributes**:
- `image_id`: AMI ID (Ubuntu, Amazon Linux, etc.)
- `instance_type`: Size of instance (t2.micro, t2.small, etc.)
- `security_groups`: EC2 security group ID
- `user_data`: Bash script executed on instance startup

**Why**: Every EC2 created from this template has same configuration.

---

### **2. User Data Script (base64 encoded)**

**What it does**: Runs on EC2 instance first boot.

**Script breakdown** (from terraform.tfvars):

```bash
#!/bin/bash                              # Start bash script
apt-get update -y                        # Update package list
apt-get install -y apache2               # Install Apache web server
systemctl start apache2                  # Start Apache now
systemctl enable apache2                 # Auto-start Apache on reboot
echo "<h1>Success!..." > /var/www/html/index.html   # Create homepage
```

**Why**: Automatically configures Apache without manual SSH.

**🔴 CRITICAL**: Must be `base64encode(var.user_data)` for AWS to execute!

---

### **3. Auto Scaling Group (aws_autoscaling_group)**

**What it does**: Automatically creates/destroys EC2 instances based on settings.

**Key Attributes**:
- `min_size`: 1 - Always at least 1 instance running
- `desired_capacity`: 2 - Target number of instances
- `max_size`: 4 - Cap at 4 to control costs
- `vpc_zone_identifier`: Private subnets (where to place instances)
- `target_group_arns`: Register instances with ALB
- `health_check_type`: "ELB" - Use ALB health checks
- `health_check_grace_period`: 300s - Wait 5min before first health check

**Why**: Maintains desired number of healthy instances automatically.

---

## 📥 Input Variables

| Variable | Type | Description | Example |
|----------|------|-------------|---------|
| `autoscaling_group_name` | string | Name of ASG | "Terraform-Module-ASG" |
| `launch_template_name` | string | Name of launch template | "Terraform-Module-Launch-Template" |
| `ami_id` | string | AMI ID for EC2 | "ami-07062e2a343acc423" |
| `instance_type` | string | EC2 size | "t2.micro" |
| `private_subnets_ids` | list(string) | Private subnet IDs | ["subnet-xxx", "subnet-yyy"] |
| `ec2_sg_id` | string | EC2 security group ID | "sg-xxxxx" |
| `target_group_arn` | string | ALB target group ARN | "arn:aws:elasticloadbalancing:..." |
| `desired_capacity` | number | Desired instances | 2 |
| `max_size` | number | Maximum instances | 4 |
| `min_size` | number | Minimum instances | 1 |
| `user_data` | string | Startup script | (bash script) |

---

## 📤 Outputs

| Output | Description |
|--------|-------------|
| `asg_name` | Name of Auto Scaling Group |
| `asg_arn` | ARN of Auto Scaling Group |
| `launch_template_id` | ID of launch template |

---

## 🔄 Scaling Scenarios

### **Initial Deployment**

```
desired_capacity = 2
→ ASG creates 2 EC2 instances
→ Each runs user_data (installs Apache)
→ Both register with ALB target group
→ ALB health checks both
→ Both serve traffic
```

### **Scale Up** (manual or CloudWatch alarm)

```
Current: 2 instances running
Target: 3 instances
→ ASG launches 1 new instance
→ New instance runs user_data
→ Registers with ALB after health check passes
→ Now receives traffic
→ Total: 3 instances
```

### **Scale Down**

```
Current: 3 instances running
Target: 2 instances
→ ASG terminates oldest instance
→ ALB removes it from target group first
→ Gracefully stops sending traffic
→ Existing connections complete
→ Total: 2 instances
```

### **Unhealthy Instance Replacement**

```
EC2 instance crashes or stops responding
→ ALB health check fails (2 consecutive failures)
→ ASG detects unhealthy instance
→ Terminates the failed instance
→ Launches replacement
→ Replacement runs user_data
→ New instance registers with ALB
→ Transparent to users (other instances serving traffic)
```

---

## 📊 Scaling Configuration

| Parameter | Value | Purpose |
|-----------|-------|---------|
| **Min Size** | 1 | At least 1 instance always running |
| **Desired** | 2 | Normal operation with 2 instances |
| **Max Size** | 4 | Scale up to max 4 during high load |

---

## 💡 Key Features

1. **Self-Healing**: Automatically replaces failed instances
2. **High Availability**: Instances spread across multiple AZs
3. **Zero-Downtime**: Updates without interrupting service
4. **Cost Control**: Scales down during low traffic
5. **Health Integration**: Uses ALB health checks

---

## 🔄 Instance Lifecycle

```
1. ASG launches instance from launch template
2. Instance boots up (obtains private IP)
3. User data script runs (installs Apache)
4. Instance registers with ALB target group
5. ALB health check starts (30s interval)
6. After 2 successful checks → marked healthy
7. ALB sends traffic to instance
8. Serves requests for users

On unhealthy:
9. 2 consecutive health check failures
10. ASG terminates unhealthy instance
11. Launches replacement
12. Goes through steps 2-7 again
```

---

## 🔐 Security

- **Private Subnets**: Instances not directly exposed to internet
- **Security Group**: Only accepts traffic from ALB (port 80)
- **No Public IPs**: Instances cannot be directly SSH'd (unless bastion)
- **User Data**: Runs as ec2-user (not root)

---

## 🐛 Troubleshooting

**Issue**: Instances not spinning up
- **Check**: Private subnets are correct
- **Check**: EC2 security group ID is correct
- **Check**: IAM permissions allow EC2 creation

**Issue**: Instances spin up but don't get traffic
- **Check**: User data ran (check `/var/log/cloud-init-output.log` on EC2)
- **Check**: Apache is running (`systemctl status apache2`)
- **Check**: ALB health checks passing

**Issue**: ASG keeps replacing instances
- **Check**: user_data has errors preventing Apache from starting
- **Check**: Health check path `/` returns HTTP 200
- **Check**: `/var/www/html/index.html` file exists

---