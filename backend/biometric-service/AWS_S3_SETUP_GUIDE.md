# AWS S3 Setup Guide for BioPay Biometric Service

## 📋 Overview

This guide walks you through setting up AWS S3 for storing face images in the BioPay Biometric Service. Images are encrypted at rest and organized by user/merchant ID.

---

## 🎯 What You'll Need

- AWS Account (free tier eligible)
- AWS CLI (optional but recommended)
- 5-10 minutes

---

## 📝 Step-by-Step Setup

### Step 1: Create AWS Account

1. Go to [AWS Console](https://aws.amazon.com/)
2. Click **Create an AWS Account**
3. Follow the registration process
4. Verify your email and payment method

> **Note**: AWS Free Tier includes 5GB of S3 storage for 12 months

---

### Step 2: Create S3 Bucket

#### Option A: Using AWS Console (Recommended for beginners)

1. **Sign in to AWS Console**
   - Go to https://console.aws.amazon.com/
   - Sign in with your credentials

2. **Navigate to S3**
   - Search for "S3" in the top search bar
   - Click on "S3" service

3. **Create Bucket**
   - Click **Create bucket** button
   
4. **Configure Bucket Settings**

   **General Configuration:**
   ```
   Bucket name: biopay-biometric-images
   AWS Region: us-east-1 (or your preferred region)
   ```
   
   > ⚠️ **Bucket names must be globally unique**. If taken, try:
   > - `biopay-biometric-images-prod`
   > - `yourcompany-biopay-images`
   > - `biopay-faces-2025`

   **Object Ownership:**
   - Select: **ACLs disabled (recommended)**

   **Block Public Access:**
   - ✅ **Keep all boxes checked** (Block all public access)
   - This ensures images are private

   **Bucket Versioning:**
   - Select: **Disable** (optional: enable for backup)

   **Default Encryption:**
   - Enable: **Server-side encryption**
   - Encryption type: **Amazon S3 managed keys (SSE-S3)**
   - This encrypts all images at rest

   **Advanced Settings:**
   - Object Lock: **Disable**

5. **Create Bucket**
   - Click **Create bucket** at the bottom
   - ✅ Success! Your bucket is created

---

#### Option B: Using AWS CLI

```bash
# Install AWS CLI
# Windows: choco install awscli
# Mac: brew install awscli
# Linux: sudo apt-get install awscli

# Configure AWS CLI
aws configure
# Enter:
# - AWS Access Key ID
# - AWS Secret Access Key
# - Default region: us-east-1
# - Default output format: json

# Create bucket with encryption
aws s3api create-bucket \
  --bucket biopay-biometric-images \
  --region us-east-1

# Enable encryption
aws s3api put-bucket-encryption \
  --bucket biopay-biometric-images \
  --server-side-encryption-configuration '{
    "Rules": [{
      "ApplyServerSideEncryptionByDefault": {
        "SSEAlgorithm": "AES256"
      }
    }]
  }'

# Block public access
aws s3api put-public-access-block \
  --bucket biopay-biometric-images \
  --public-access-block-configuration \
    "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"
```

---

### Step 3: Create IAM User for Biometric Service

The biometric service needs its own credentials to access S3.

1. **Navigate to IAM**
   - In AWS Console, search for "IAM"
   - Click on **IAM** service

2. **Create User**
   - Click **Users** in left sidebar
   - Click **Create user**

3. **User Details**
   ```
   User name: biopay-biometric-service
   ```
   - ✅ Check: **Provide user access to AWS Management Console** (optional)
   - Select: **I want to create an IAM user**

4. **Set Permissions**
   - Select: **Attach policies directly**
   - Click **Create policy**

5. **Create Custom Policy**

   Click **JSON** tab and paste:

   ```json
   {
     "Version": "2012-10-17",
     "Statement": [
       {
         "Effect": "Allow",
         "Action": [
           "s3:PutObject",
           "s3:GetObject",
           "s3:DeleteObject",
           "s3:ListBucket"
         ],
         "Resource": [
           "arn:aws:s3:::biopay-biometric-images",
           "arn:aws:s3:::biopay-biometric-images/*"
         ]
       }
     ]
   }
   ```

   **Policy Details:**
   ```
   Policy name: BiometricServiceS3Access
   Description: Allows biometric service to manage face images in S3
   ```

   Click **Create policy**

6. **Attach Policy to User**
   - Go back to user creation
   - Refresh policies list
   - Search for `BiometricServiceS3Access`
   - ✅ Check the policy
   - Click **Next**

7. **Review and Create**
   - Review user settings
   - Click **Create user**

---

### Step 4: Generate Access Keys

1. **Select the User**
   - Click on `biopay-biometric-service` user

2. **Create Access Key**
   - Click **Security credentials** tab
   - Scroll to **Access keys** section
   - Click **Create access key**

3. **Select Use Case**
   - Choose: **Application running outside AWS**
   - Check confirmation box
   - Click **Next**

4. **Set Description**
   ```
   Description: BioPay Biometric Service Production
   ```
   - Click **Create access key**

5. **Save Credentials** ⚠️ IMPORTANT
   
   You'll see:
   ```
   Access key ID: AKIAIOSFODNN7EXAMPLE
   Secret access key: wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY
   ```

   **Download the .csv file** or copy these values immediately!
   
   > ⚠️ **Security Warning**: The secret key is shown only once. If you lose it, you'll need to create new credentials.

---

### Step 5: Configure Biometric Service

1. **Update `.env` file**

   ```bash
   cd backend/biometric-service
   cp .env.example .env
   ```

2. **Edit `.env`**

   ```env
   # AWS S3 Configuration
   AWS_ACCESS_KEY_ID=AKIAIOSFODNN7EXAMPLE
   AWS_SECRET_ACCESS_KEY=wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY
   AWS_REGION=us-east-1
   S3_BUCKET_NAME=biopay-biometric-images
   ```

   Replace with your actual credentials from Step 4.

3. **Verify Configuration**

   ```bash
   # Start the service
   python run.py

   # Test S3 connection (optional)
   python -c "
   from app.services.s3_service import s3_service
   print('Checking S3 bucket...')
   exists = s3_service.check_bucket_exists()
   print(f'Bucket exists: {exists}')
   "
   ```

---

## 🔒 Security Best Practices

### 1. Never Commit Credentials

Add to `.gitignore`:
```
.env
.env.local
.env.production
*.pem
*.key
aws-credentials.csv
```

### 2. Use Environment Variables in Production

**Docker:**
```yaml
# docker-compose.yml
services:
  biometric-service:
    environment:
      - AWS_ACCESS_KEY_ID=${AWS_ACCESS_KEY_ID}
      - AWS_SECRET_ACCESS_KEY=${AWS_SECRET_ACCESS_KEY}
```

**Kubernetes:**
```yaml
# secret.yaml
apiVersion: v1
kind: Secret
metadata:
  name: aws-credentials
type: Opaque
stringData:
  AWS_ACCESS_KEY_ID: your-access-key
  AWS_SECRET_ACCESS_KEY: your-secret-key
```

### 3. Rotate Access Keys Regularly

- Rotate every 90 days
- Use AWS IAM to create new keys
- Update `.env` and restart service
- Delete old keys

### 4. Enable MFA for IAM User

1. Go to IAM > Users > biopay-biometric-service
2. Security credentials tab
3. Assign MFA device
4. Use authenticator app (Google Authenticator, Authy)

### 5. Monitor S3 Access

Enable CloudTrail logging:
```bash
aws cloudtrail create-trail \
  --name biopay-s3-audit \
  --s3-bucket-name your-logging-bucket
```

---

## 📊 Bucket Organization

The service automatically organizes images:

```
biopay-biometric-images/
├── enrollment/
│   ├── 1/                          # User ID 1
│   │   ├── uuid-1.jpg
│   │   └── uuid-2.jpg
│   ├── 2/                          # User ID 2
│   │   └── uuid-3.jpg
│   └── ...
└── verification/
    ├── 1/
    │   └── uuid-4.jpg
    └── ...
```

---

## 💰 Cost Estimation

### Free Tier (First 12 Months)
- **Storage**: 5 GB
- **Requests**: 20,000 GET, 2,000 PUT
- **Data Transfer**: 15 GB out

### After Free Tier (Approximate)
For 10,000 users with 2 images each (avg 100KB):
- **Storage**: 2 GB × $0.023/GB = $0.046/month
- **Requests**: 20,000 uploads × $0.005/1000 = $0.10/month
- **Total**: ~$0.15/month

### Cost Optimization
1. **Enable Lifecycle Policies** - Move old images to Glacier
2. **Compress Images** - Reduce from 500KB to 100KB
3. **Delete Failed Enrollments** - Remove rejected images

---

## 🧪 Testing S3 Integration

### 1. Test Upload

```python
# test_s3.py
import asyncio
from app.services.s3_service import s3_service

async def test_upload():
    # Create test image
    test_data = b"fake image data for testing"
    
    # Upload
    url = await s3_service.upload_image(
        image_data=test_data,
        user_id=9999,
        image_type="test"
    )
    
    print(f"✅ Upload successful: {url}")
    return url

asyncio.run(test_upload())
```

### 2. Test Download

```python
async def test_download(url):
    data = await s3_service.download_image(url)
    if data:
        print(f"✅ Download successful: {len(data)} bytes")
    else:
        print("❌ Download failed")

asyncio.run(test_download(your_s3_url))
```

### 3. Test Delete

```python
async def test_delete(url):
    success = await s3_service.delete_image(url)
    print(f"{'✅' if success else '❌'} Delete {'successful' if success else 'failed'}")

asyncio.run(test_delete(your_s3_url))
```

---

## 🔧 Troubleshooting

### Issue: "Access Denied" Error

**Causes:**
- Incorrect credentials
- IAM policy doesn't allow action
- Bucket name mismatch

**Solutions:**
```bash
# Verify credentials
aws s3 ls s3://biopay-biometric-images --profile biopay

# Check IAM policy
aws iam get-user-policy --user-name biopay-biometric-service --policy-name BiometricServiceS3Access

# Test bucket access
aws s3 ls s3://biopay-biometric-images
```

### Issue: "NoSuchBucket" Error

**Solution:**
- Verify bucket name in `.env` matches actual bucket
- Check region is correct
- Ensure bucket wasn't deleted

### Issue: Slow Upload/Download

**Solutions:**
1. **Use Correct Region**: Set `AWS_REGION` to closest region
2. **Optimize Image Size**: Resize before upload
3. **Use Transfer Acceleration**: Enable on bucket

```bash
aws s3api put-bucket-accelerate-configuration \
  --bucket biopay-biometric-images \
  --accelerate-configuration Status=Enabled
```

### Issue: High Costs

**Solutions:**
1. **Check for Orphaned Files**: Delete test/failed uploads
2. **Enable Lifecycle Policy**: Auto-delete old files
3. **Compress Images**: Use JPEG with 85% quality

---

## 🚀 Production Checklist

- [ ] Bucket created with encryption enabled
- [ ] IAM user created with minimal permissions
- [ ] Access keys generated and stored securely
- [ ] Credentials added to `.env` (not committed)
- [ ] Public access blocked on bucket
- [ ] Tested upload/download/delete operations
- [ ] CloudTrail logging enabled (optional)
- [ ] Lifecycle policy configured (optional)
- [ ] Cost alerts set up
- [ ] Backup strategy defined

---

## 🌐 Alternative: Using IAM Roles (Recommended for Production)

Instead of access keys, use IAM roles when running on AWS:

### For EC2 Instances

1. **Create IAM Role**
   ```
   Role name: BiometricServiceEC2Role
   Trusted entity: EC2
   Attach policy: BiometricServiceS3Access
   ```

2. **Attach to EC2 Instance**
   - EC2 Console > Instances
   - Select instance > Actions > Security > Modify IAM role
   - Select `BiometricServiceEC2Role`

3. **Update Code**
   ```python
   # No need for AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY
   # boto3 automatically uses instance role
   ```

### For ECS/Fargate

```yaml
# task-definition.json
{
  "taskRoleArn": "arn:aws:iam::account-id:role/BiometricServiceEC2Role",
  "containerDefinitions": [...]
}
```

---

## 📚 Additional Resources

- [AWS S3 Documentation](https://docs.aws.amazon.com/s3/)
- [IAM Best Practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
- [S3 Pricing Calculator](https://calculator.aws/)
- [AWS Free Tier](https://aws.amazon.com/free/)

---

## 🆘 Need Help?

**Common Questions:**

**Q: Can I use a different cloud provider?**
A: Yes! The service can be adapted for:
- Google Cloud Storage (GCS)
- Azure Blob Storage
- MinIO (self-hosted S3-compatible)

**Q: Do I need S3 for development?**
A: No, you can skip S3 in development. The service will work without it, just won't store images.

**Q: How much does S3 cost for my use case?**
A: Use the [AWS Pricing Calculator](https://calculator.aws/) to estimate based on your expected user count.

---

**Setup Complete!** 🎉 Your S3 bucket is ready for the BioPay Biometric Service.
