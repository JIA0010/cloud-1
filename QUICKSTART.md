# Cloud-1 Quick Start (English)

## 5-Minute Setup

### Prerequisites
```bash
# macOS
brew install terraform ansible awscli jq

# Linux (Ubuntu)
sudo apt-get install terraform ansible awscli jq
```

### Step 1: Configure AWS
```bash
aws configure
# Enter your AWS credentials and set region to ap-northeast-1
```

### Step 2: Setup Environment
```bash
# Clone and setup
git clone <repo> && cd cloud-1
cp .env.example .env

# Edit .env with your passwords and domain
nano .env
```

### Step 3: Generate Passwords
```bash
# Generate 3 strong passwords for .env
openssl rand -base64 32  # Repeat 3 times
```

### Step 4: Deploy
```bash
chmod +x scripts/*.sh
./scripts/deploy.sh
```

That's it! Your WordPress site will be ready in 10-15 minutes.

### Access Your Site
```
WordPress: https://your-domain.com
Admin: https://your-domain.com/wp-admin
Database Admin: https://your-domain.com/phpmyadmin/
```

## What Gets Deployed?

✅ **EC2 Instance**: Ubuntu 20.04 LTS on t3.micro (free tier)
✅ **Docker Compose**: Multi-container application
✅ **WordPress**: Latest version with PHP-FPM
✅ **MySQL 8.0**: Database server
✅ **Nginx**: Web server with SSL/TLS
✅ **PHPMyAdmin**: Database management interface
✅ **Persistent Storage**: Data survives container restarts
✅ **Auto-Recovery**: Services restart after server reboot

## Cleanup

```bash
# Remove all AWS resources
terraform destroy
```

---

For detailed setup and troubleshooting guides:
- English: See [README.md](README.md)
- 日本語: See [SETUP_JA.md](SETUP_JA.md)
