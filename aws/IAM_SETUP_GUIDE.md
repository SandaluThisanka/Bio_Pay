# AWS IAM Setup Guide for BioPay Deployment

## 🎯 Overview

This guide will help you create an IAM user with the exact permissions needed to deploy BioPay to AWS. You'll use this IAM user for:
- AWS CLI configuration
- GitHub Actions CI/CD
- CloudFormation deployments

---

## 📋 Step-by-Step IAM User Creation

### Step 1: Sign in to AWS Console

1. Go to: https://console.aws.amazon.com/
2. Sign in with your **root account** or an admin account
3. **IMPORTANT**: Make sure you're in the **ap-southeast-1 (Singapore)** region
   - Check the region dropdown in the top-right corner
   - Change to "Asia Pacific (Singapore) ap-southeast-1"

---

### Step 2: Navigate to IAM

1. In the AWS Console search bar, type **IAM**
2. Click on **IAM** (Identity and Access Management)
3. Or go directly to: https://console.aws.amazon.com/iam/

---

### Step 3: Create New IAM User

1. Click **Users** in the left sidebar
2. Click **Create user** button
3. **User name**: `biopay-deployer` (or any name you prefer)
4. ✅ Check **"Provide user access to the AWS Management Console"** (optional - only if you want this user to login to console)
5. Click **Next**

---

### Step 4: Set Permissions

#### Option 1: Quick Setup (Recommended for Testing/University Projects)

**Attach Policies Directly:**

1. Select **"Attach policies directly"**
2. Search and select these AWS Managed Policies:

   **Required Policies:**
   - ✅ `AdministratorAccess` (Full access - easiest for university project)
   
   **OR if you want minimal permissions (see Option 2 below)**

3. Click **Next**
4. Click **Create user**

#### Option 2: Minimal Permissions (More Secure - Recommended for Production)

**Custom Policy with Least Privilege:**

1. Select **"Attach policies directly"**
2. Click **"Create policy"** button (opens new tab)
3. Click **JSON** tab
4. Paste this policy:

```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "CloudFormationAccess",
            "Effect": "Allow",
            "Action": [
                "cloudformation:*"
            ],
            "Resource": "*"
        },
        {
            "Sid": "EC2FullAccess",
            "Effect": "Allow",
            "Action": [
                "ec2:*"
            ],
            "Resource": "*"
        },
        {
            "Sid": "VPCFullAccess",
            "Effect": "Allow",
            "Action": [
                "ec2:*Vpc*",
                "ec2:*Subnet*",
                "ec2:*Gateway*",
                "ec2:*Route*",
                "ec2:*SecurityGroup*",
                "ec2:*NetworkAcl*"
            ],
            "Resource": "*"
        },
        {
            "Sid": "RDSFullAccess",
            "Effect": "Allow",
            "Action": [
                "rds:*"
            ],
            "Resource": "*"
        },
        {
            "Sid": "ECRFullAccess",
            "Effect": "Allow",
            "Action": [
                "ecr:*"
            ],
            "Resource": "*"
        },
        {
            "Sid": "IAMRoleManagement",
            "Effect": "Allow",
            "Action": [
                "iam:CreateRole",
                "iam:DeleteRole",
                "iam:GetRole",
                "iam:PassRole",
                "iam:AttachRolePolicy",
                "iam:DetachRolePolicy",
                "iam:PutRolePolicy",
                "iam:DeleteRolePolicy",
                "iam:GetRolePolicy",
                "iam:CreateInstanceProfile",
                "iam:DeleteInstanceProfile",
                "iam:GetInstanceProfile",
                "iam:AddRoleToInstanceProfile",
                "iam:RemoveRoleFromInstanceProfile",
                "iam:ListInstanceProfilesForRole",
                "iam:ListAttachedRolePolicies",
                "iam:ListRolePolicies"
            ],
            "Resource": "*"
        },
        {
            "Sid": "SSMAccess",
            "Effect": "Allow",
            "Action": [
                "ssm:*"
            ],
            "Resource": "*"
        },
        {
            "Sid": "CloudWatchAccess",
            "Effect": "Allow",
            "Action": [
                "logs:*",
                "cloudwatch:*"
            ],
            "Resource": "*"
        },
        {
            "Sid": "S3Access",
            "Effect": "Allow",
            "Action": [
                "s3:CreateBucket",
                "s3:DeleteBucket",
                "s3:GetBucketLocation",
                "s3:ListBucket",
                "s3:PutObject",
                "s3:GetObject",
                "s3:DeleteObject"
            ],
            "Resource": "*"
        }
    ]
}
```

5. Click **Next**
6. **Policy name**: `BioPay-Deployment-Policy`
7. **Description**: "Permissions for deploying BioPay infrastructure"
8. Click **Create policy**
9. Go back to the IAM user creation tab
10. Refresh the policy list
11. Search for `BioPay-Deployment-Policy` and select it
12. Click **Next**
13. Click **Create user**

---

### Step 5: Create Access Keys

1. Click on the newly created user (`biopay-deployer`)
2. Go to **"Security credentials"** tab
3. Scroll down to **"Access keys"** section
4. Click **"Create access key"**
5. Select use case: **"Command Line Interface (CLI)"**
6. ✅ Check the acknowledgment checkbox
7. Click **Next**
8. (Optional) Add description: "BioPay deployment CLI access"
9. Click **Create access key**

**⚠️ CRITICAL - SAVE THESE IMMEDIATELY:**

- **Access Key ID**: `AKIA...` (20 characters)
- **Secret Access Key**: `wJalr...` (40 characters)

**Download the .csv file** or copy both values to a secure location.

⚠️ **You cannot retrieve the Secret Access Key again after this screen!**

10. Click **Done**

---

## 🔧 Configure AWS CLI

### Windows (PowerShell):

```powershell
aws configure
```

When prompted, enter:

```
AWS Access Key ID [None]: AKIAIOSFODNN7EXAMPLE
AWS Secret Access Key [None]: wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY
Default region name [None]: ap-southeast-1
Default output format [None]: json
```

### Verify Configuration:

```powershell
# Test credentials
aws sts get-caller-identity

# Should output:
# {
#     "UserId": "AIDAI...",
#     "Account": "123456789012",
#     "Arn": "arn:aws:iam::123456789012:user/biopay-deployer"
# }
```

---

## 🔐 GitHub Secrets Configuration

Add these secrets to your GitHub repository for CI/CD:

1. Go to: `https://github.com/Uni-DevNet/bio_pay_system/settings/secrets/actions`
2. Click **"New repository secret"**
3. Add each of these:

| Secret Name | Value | Description |
|-------------|-------|-------------|
| `AWS_ACCESS_KEY_ID` | `AKIA...` | Your IAM access key ID |
| `AWS_SECRET_ACCESS_KEY` | `wJalr...` | Your IAM secret key |
| `AWS_REGION` | `ap-southeast-1` | AWS region |
| `APP_SERVER_INSTANCE_ID` | `i-0abc123...` | EC2 instance ID (after deployment) |
| `VITE_API_URL` | `http://YOUR_EC2_IP:8080/api/v1` | API URL (after deployment) |
| `ETHEREUM_RPC_URL` | `https://sepolia.infura.io/v3/YOUR_KEY` | Blockchain RPC |
| `CONTRACT_ADDRESS` | `0x...` | Your contract address |

---

## 🛡️ Security Best Practices

### 1. Enable MFA (Multi-Factor Authentication)

1. Go to IAM → Users → `biopay-deployer`
2. Click **"Security credentials"** tab
3. Under **"Multi-factor authentication (MFA)"**, click **"Assign MFA device"**
4. Follow the setup wizard (use Google Authenticator or Authy app)

### 2. Rotate Access Keys Regularly

- **Every 90 days**: Create new access keys, update GitHub secrets, delete old keys
- Go to: IAM → Users → Security credentials → Access keys → Deactivate/Delete

### 3. Monitor Usage

1. Enable CloudTrail (optional, costs extra):
   - Services → CloudTrail → Create trail
   - Monitor all IAM user activities

2. Check IAM Access Analyzer:
   - IAM → Access Analyzer
   - Review unused permissions

### 4. Never Share Access Keys

- ❌ Never commit access keys to Git
- ❌ Never share keys in chat/email
- ❌ Never hardcode keys in code
- ✅ Use GitHub Secrets for CI/CD
- ✅ Use `.env` files (add to `.gitignore`)

---

## 📊 Policy Breakdown (What Each Permission Does)

| Permission | Why Needed | Used For |
|------------|------------|----------|
| `cloudformation:*` | Deploy infrastructure as code | Creating VPC, EC2, RDS stacks |
| `ec2:*` | Manage EC2 instances | Application server, key pairs, security groups |
| `rds:*` | Manage databases | PostgreSQL RDS instance |
| `ecr:*` | Docker image registry | Storing Docker images |
| `iam:CreateRole` | Create service roles | EC2 instance roles, permissions |
| `ssm:*` | Systems Manager | Deployment commands, parameter store |
| `logs:*` | CloudWatch logging | Application logs, monitoring |
| `s3:*` | Object storage | (Optional) For future file uploads |

---

## ✅ Verification Checklist

Before deployment, verify:

- [ ] IAM user created successfully
- [ ] Access keys generated and saved securely
- [ ] AWS CLI configured with `aws configure`
- [ ] Can run `aws sts get-caller-identity` successfully
- [ ] GitHub Secrets added (at least AWS keys)
- [ ] Region set to `ap-southeast-1`
- [ ] MFA enabled (recommended)

---

## 🚨 Troubleshooting

### Error: "User is not authorized to perform..."

**Solution**: Your IAM user doesn't have sufficient permissions.
- Go back to IAM → Users → Permissions
- Attach `AdministratorAccess` policy (easiest)
- Or add the missing specific permission to your custom policy

### Error: "Invalid credentials"

**Solution**: Access keys are incorrect or expired.
```powershell
# Reconfigure AWS CLI
aws configure
# Enter new access keys
```

### Error: "No default region configured"

**Solution**: Set default region.
```powershell
aws configure set region ap-southeast-1
```

### Access Denied when creating EC2 instances

**Solution**: Add EC2 permissions:
- IAM → Users → Add permissions → Attach `AmazonEC2FullAccess`

---

## 📞 Need Help?

If you encounter issues:

1. **Check IAM Policy Simulator**:
   - IAM → Policy Simulator
   - Test if user can perform specific actions

2. **Review CloudTrail Logs**:
   - CloudTrail → Event history
   - See which API calls are failing

3. **AWS Support**:
   - For university projects: Use AWS Educate support
   - Basic support is free

---

## 🎓 University Project Note

For university projects and learning:
- **Use `AdministratorAccess` policy** - simplest and fastest
- **Enable AWS Free Tier alerts** to avoid unexpected charges
- **Delete resources after demo** to save costs
- **Never expose access keys publicly**

---

## 💰 Cost Optimization

Even with Free Tier, follow these tips:

1. **Stop EC2 instances when not in use**:
   ```powershell
   aws ec2 stop-instances --instance-ids i-1234567890abcdef0 --region ap-southeast-1
   ```

2. **Delete CloudFormation stacks after testing**:
   ```powershell
   aws cloudformation delete-stack --stack-name biopay-production-compute --region ap-southeast-1
   ```

3. **Set up Billing Alerts**:
   - Billing Dashboard → Billing preferences
   - ✅ Enable "Receive Free Tier Usage Alerts"
   - Set email notification

---

## 🎉 Ready to Deploy!

Once your IAM user is set up:

1. **Run deployment script**:
   ```powershell
   cd aws
   .\deploy-infrastructure.ps1
   ```

2. **Or follow manual steps** in `DEPLOYMENT_STEPS.md`

3. **Monitor progress** in CloudFormation console:
   - https://ap-southeast-1.console.aws.amazon.com/cloudformation/

---

## 📚 Additional Resources

- [AWS IAM Best Practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
- [AWS Free Tier](https://aws.amazon.com/free/)
- [AWS CLI Documentation](https://docs.aws.amazon.com/cli/)
- [CloudFormation User Guide](https://docs.aws.amazon.com/cloudformation/)

---

**Created for BioPay University Project**  
**Region: ap-southeast-1 (Singapore)**  
**Last Updated: 2025-11-24**
