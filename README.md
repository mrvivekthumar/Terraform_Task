# Terraform AWS Infrastructure - Multi-Tier Application Setup

## 📋 Overview

This Terraform project provisions a complete, production-ready AWS infrastructure for a multi-tier application using an Application Load Balancer (ALB) and Auto Scaling Group (ASG) with EC2 instances running Apache web server.

### Architecture

```
Internet (User Request)
    ↓
ALB (Public Subnets) - Port 80
    ↓
Security Group Rules (ALB → EC2 on port 80)
    ↓
EC2 Instances (Private Subnets) - Apache on Port 80
    ↓
NAT Gateway (for outbound traffic)
```

---

## 🏗️ Infrastructure Components

### **1. VPC (Virtual Private Cloud)**
- **CIDR Block**: 10.0.0.0/16
- **Public Subnets**: 2 subnets across different AZs for ALB
- **Private Subnets**: 2 subnets across different AZs for EC2 instances
- **Internet Gateway (IGW)**: Routes public traffic (0.0.0.0/0)
- **NAT Gateway**: Allows private EC2 instances to download packages

### **2. Security Groups**
- **ALB Security Group**: Allows inbound HTTP (port 80,443) from anywhere (0.0.0.0/0)
- **EC2 Security Group**: Allows inbound HTTP (port 80) only from ALB security group

### **3. Application Load Balancer (ALB)**
- **Location**: Public subnets
- **Target Group**: Routes traffic to EC2 instances on port 80
- **Health Check**: Monitors EC2 instance health every 30 seconds
- **Listener**: Listens on port 80 and forwards to target group

### **4. Auto Scaling Group (ASG)**
- **Launch Template**: Contains AMI, instance type, and user data script
- **User Data**: Installs and starts Apache web server on EC2 instances
- **Min Size**: 1 instance
- **Desired Capacity**: 2 instances
- **Max Size**: 4 instances
- **Health Check Type**: ELB (relies on ALB health checks)

---

## 📁 Project Structure

```
/Terraform/
├── README.md                    # Root level documentation
├── main.tf                      # Module declarations and configuration
├── variables.tf                 # Root level variables
├── terraform.tfvars             # Variable values
├── outputs.tf                   # Root level outputs
├── provider.tf                  # AWS provider configuration
│
├── modules/
│   ├── vpc/
│   │   ├── README.md           # VPC module documentation
│   │   ├── vpc.tf              # VPC, IGW, NAT Gateway resources
│   │   ├── public_subnets.tf    # Public subnet creation
│   │   ├── private_subnets.tf   # Private subnet creation
│   │   ├── public_routing.tf    # Public route table and routes
│   │   ├── private-routing.tf   # Private route table and routes
│   │   ├── variables.tf         # VPC module input variables
│   │   └── outputs.tf           # VPC module outputs
│   │
│   ├── sg/
│   │   ├── README.md           # Security Group module documentation
│   │   ├── sg.tf               # ALB and EC2 security groups
│   │   ├── variables.tf         # SG module input variables
│   │   └── output.tf            # SG module outputs
│   │
│   ├── alb/
│   │   ├── README.md           # ALB module documentation
│   │   ├── alb.tf              # ALB and target group resources
│   │   ├── listener.tf          # ALB listener and routing rules
│   │   ├── variables.tf         # ALB module input variables
│   │   └── outputs.tf           # ALB module outputs
│   │
│   └── asg/
│       ├── README.md           # ASG module documentation
│       ├── asg.tf              # Launch template and ASG resources
│       ├── variables.tf         # ASG module input variables
│       └── outputs.tf           # ASG module outputs
```

---

## 🚀 Prerequisites

- **Terraform**: Version >= 1.0
- **AWS CLI**: Configured with appropriate credentials
- **AWS Account**: With permissions to create VPC, EC2, ALB, and IAM resources
- **Region**: us-east-2 (configurable in `provider.tf`)

---

## 📝 Quick Start

### 1. Initialize Terraform

```bash
terraform init
```

This downloads the AWS provider and initializes the working directory.

### 2. Review the Plan

```bash
terraform plan
```

This shows all resources that will be created without making any changes.

### 3. Apply Configuration

```bash
terraform apply
```

This creates all infrastructure. Type `yes` when prompted.

### 4. Get Outputs

```bash
terraform output
```

Output includes:
- **alb_dns_name**: DNS name to access your application
- **vpc_id**: ID of the created VPC
- **asg_name**: Name of the Auto Scaling Group

### 5. Test the Application

```bash
http://<alb_dns_name>
```

You should see: `Success! You are connected to: ip-10-0-xx-xx`

### 6. Destroy Infrastructure

```bash
terraform destroy
```

---

## 📊 Input Variables

| Variable | Type | Description | Example |
|----------|------|-------------|---------|
| `vpc_name` | string | Name of the VPC | "Terraform-Module-VPC" |
| `vpc_cidr` | string | CIDR block for VPC | "10.0.0.0/16" |
| `public_cidr_block` | list(string) | CIDR blocks for public subnets | ["10.0.1.0/24", "10.0.2.0/24"] |
| `private_cidr_block` | list(string) | CIDR blocks for private subnets | ["10.0.10.0/24", "10.0.20.0/24"] |
| `public_availability_zones` | list(string) | AZs for public subnets | ["us-east-2a", "us-east-2b"] |
| `private_availability_zones` | list(string) | AZs for private subnets | ["us-east-2a", "us-east-2b"] |
| `alb_name` | string | Name of the ALB | "Terraform-Module-ALB" |
| `target_group_name` | string | Name of target group | "Terraform-Module-Target-Group" |
| `launch_template_name` | string | Name of launch template | "Terraform-Module-Launch-Template" |
| `autoscaling_group_name` | string | Name of ASG | "Terraform-Module-ASG" |
| `ami_id` | string | AMI ID for EC2 instances | "ami-07062e2a343acc423" |
| `instance_type` | string | EC2 instance type | "t2.micro" |
| `user_data` | string | Bash script to run on EC2 startup | (see terraform.tfvars) |
| `desired_capacity` | number | Desired number of running instances | 2 |
| `min_size` | number | Minimum instances in ASG | 1 |
| `max_size` | number | Maximum instances in ASG | 4 |

---

## 📤 Outputs

```bash
terraform output
```

| Output | Description |
|--------|-------------|
| `alb_dns_name` | Public DNS name of ALB |
| `alb_arn` | Amazon Resource Name of ALB |
| `target_group_arn` | ARN of the target group |
| `asg_name` | Name of Auto Scaling Group |
| `vpc_id` | ID of created VPC |

---

## 🔐 Security Considerations

1. **Public vs Private Subnets**: ALB is public, EC2 is private
2. **Security Group Rules**: ALB accepts 0.0.0.0/0, EC2 only from ALB
3. **NAT Gateway**: EC2 instances can download packages without internet exposure
4. **Health Checks**: ALB removes unhealthy instances automatically

---

## 💰 Cost Estimation

- **VPC**: Free
- **NAT Gateway**: ~$32/month
- **ALB**: ~$16/month
- **EC2 (t2.micro)**: ~$8.50/month per instance
- **Elastic IP**: Free (with NAT Gateway)

**Total**: ~$60-80/month (varies by data transfer)

---

## 🔧 Customization

### Change Instance Type

```hcl
instance_type = "t2.small"
```

### Scale Up/Down

```hcl
desired_capacity = 3
max_size         = 5
```

### Change Region

```hcl
provider "aws" {
  region = "us-west-2"
}
```

---

## Output Image

<p align="center">
  <img src="./public/output.png" width="80%" height="80%">
</p>


## 📚 Additional Resources

- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS VPC Best Practices](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Subnets.html)
- [ALB Documentation](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/)
- [Auto Scaling Groups](https://docs.aws.amazon.com/autoscaling/ec2/userguide/auto-scaling-groups.html)

---