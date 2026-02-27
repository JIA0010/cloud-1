# Cloud-1: Automated WordPress Deployment

Automated deployment of a fully functional WordPress site on AWS EC2 using Terraform and Ansible.

## Project Overview

Cloud-1 is an infrastructure-as-code (IaC) project that deploys a production-ready WordPress environment with the following components:

- **WordPress**: Latest version running in a Docker container
- **MySQL 8.0**: Database server with persistent storage
- **PHPMyAdmin**: Web-based database management interface
- **Nginx**: Reverse proxy and web server with SSL/TLS support
- **Docker Compose**: Multi-container orchestration

## Features

✅ **Full Automation**: Complete deployment via Terraform and Ansible  
✅ **Auto-Recovery**: Services automatically restart after server reboot  
✅ **Data Persistence**: Database and files survive container restarts  
✅ **Security**: TLS/SSL support, proper firewall rules, containerized services  
✅ **Scalability**: Can deploy to multiple servers in parallel  
✅ **Easy Backup**: Built-in backup scripts for database and files  
✅ **Self-Signed SSL**: Automated certificate generation  

## Prerequisites

### Local Machine
- Terraform >= 1.0
- Ansible >= 2.10
- AWS CLI configured with credentials
- Git
- OpenSSL (for certificate generation)

### AWS Account
- Active AWS account with appropriate IAM permissions
- Free tier or available credits

### Target Instances
- Ubuntu 20.04 LTS
- SSH access enabled
- Python 3 installed
- Sufficient disk space (minimum 20GB recommended)

## Quick Start

### 1. Clone the Repository

```bash
git clone <repo-url>
cd cloud-1
```

### 2. Configure Environment Variables

```bash
cp .env.example .env
# Edit .env with your configuration
nano .env
```

Key variables to configure:
- `MYSQL_ROOT_PASSWORD`: Strong password for MySQL root
- `MYSQL_PASSWORD`: Password for WordPress database user
- `WORDPRESS_ADMIN_PASSWORD`: WordPress admin password
- `DOMAIN_NAME`: Your domain name

### 3. Make Scripts Executable

```bash
chmod +x scripts/deploy.sh
chmod +x scripts/backup.sh
chmod +x scripts/init.sh
```

### 4. Deploy

```bash
./scripts/deploy.sh
```

The script will:
1. Check prerequisites
2. Initialize Terraform
3. Plan infrastructure changes
4. Apply Terraform configuration
5. Generate Ansible inventory from EC2 instances
6. Execute Ansible playbook to configure services
7. Start Docker containers

### 5. Verify Deployment

After deployment completes:

```bash
# Get EC2 instance IPs
terraform output ec2_instance_ips

# Check Docker services
docker-compose -f docker-compose.yml ps

# Access WordPress
https://your-domain.com

# Access PHPMyAdmin
https://your-domain.com/phpmyadmin/
```

## Directory Structure

```
cloud-1/
├── terraform/           # Infrastructure as Code
│   ├── main.tf
│   ├── provider.tf
│   ├── vpc.tf
│   └── ec2.tf
├── ansible/             # Configuration Management
│   ├── playbook.yml
│   ├── inventory.ini
│   ├── env.j2
│   └── templates/
├── docker/              # Docker Configuration
│   ├── nginx/           # Web server
│   ├── mysql/           # Database
│   ├── wordpress/       # WordPress
│   └── phpmyadmin/      # Database interface
├── scripts/             # Deployment Scripts
│   ├── deploy.sh        # Main deployment
│   ├── backup.sh        # Backup utility
│   └── init.sh          # Instance initialization
├── docker-compose.yml   # Container orchestration
├── .env.example         # Environment template
└── README.md            # This file
```

## Configuration Details

### Docker Services

All services run in separate containers for security and flexibility:

- **cloud1_mysql**: MySQL 8.0 database server
- **cloud1_wordpress**: WordPress with PHP-FPM
- **cloud1_nginx**: Nginx reverse proxy and cache
- **cloud1_phpmyadmin**: PHPMyAdmin admin interface

### Persistent Storage

Data is stored in named volumes managed by Docker:

- `mysql_data`: Database files
- `wordpress_data`: WordPress installation and uploads
- `phpmyadmin_data`: PHPMyAdmin sessions

### Network

All containers communicate over an internal Docker bridge network (`cloud1_network`).
No direct database access from the internet.

### SSL/TLS

- Self-signed certificates are generated automatically
- For production, use Let's Encrypt or your own certificates
- Place certificates in `docker/nginx/ssl/`

## Maintenance

### Regular Backups

```bash
./scripts/backup.sh /opt/cloud1
```

Backups are stored in `/opt/cloud1/backups/` and automatically cleaned after 7 days.

### View Logs

```bash
# Nginx logs
cd /opt/cloud1 && docker-compose logs nginx

# MySQL logs
docker-compose logs mysql

# WordPress logs
docker-compose logs wordpress
```

### Update Services

```bash
cd /opt/cloud1
docker-compose pull
docker-compose up -d
```

### Stop Services

```bash
cd /opt/cloud1
docker-compose down
```

### Restart Services

```bash
cd /opt/cloud1
docker-compose restart
```

## Troubleshooting

### Instance fails to start

Check Terraform output:
```bash
terraform output
```

### Services not running

```bash
cd /opt/cloud1
docker-compose ps
docker-compose logs
```

### Database connection error

Verify MySQL container is healthy:
```bash
docker-compose exec mysql mysqladmin ping -pYOUR_PASSWORD
```

### Cannot access WordPress

1. Check Nginx is running: `docker-compose logs nginx`
2. Verify SSL certificates exist: `ls docker/nginx/ssl/`
3. Check DNS resolution: `nslookup your-domain.com`

### Memory/CPU issues

Check instance size in `main.tf`:
```terraform
instance_type = "t3.micro"  # Change to t3.small if needed
```

## Security Best Practices

✓ Change default passwords immediately  
✓ Keep Docker images updated  
✓ Regularly backup your data  
✓ Monitor access logs  
✓ Use strong SSL certificates in production  
✓ Keep WordPress and plugins updated  
✓ Use security plugins (e.g., Wordfence)  
✓ Limit SSH access  
✓ Enable AWS CloudTrail for audit logging  

## Cost Optimization

For free tier usage:

- Use `t3.micro` instance type (eligible for free tier)
- Delete instances when not in use
- Monitor AWS billing dashboard
- Set up AWS billing alerts

To destroy all resources:

```bash
terraform destroy
```

## Advanced Configuration

### Deploy to Multiple Instances

Update `main.tf`:
```terraform
variable "instance_count" {
  default = 3  # Deploy to 3 instances
}
```

### Use Custom Domain with HTTPS

1. Obtain SSL certificate from Let's Encrypt or your provider
2. Place certificate and key in `docker/nginx/ssl/`
3. Update `DOMAIN_NAME` in `.env`

### Enable Database Replication

Update `docker/mysql/my.cnf` with replication settings and add slave containers to `docker-compose.yml`

## Support and Contributing

For issues or questions:
1. Check AWS console for instance health
2. Review logs in Docker containers
3. Verify environment variables in `.env`
4. Consult AWS and Terraform documentation

## License

This project is part of 42 École curriculum.

## Deployment Checklist

Before going live:

- [ ] Configure `.env` with strong passwords
- [ ] Test backup functionality
- [ ] Verify SSL/TLS certificates
- [ ] Set up WordPress admin account
- [ ] Configure WordPress site settings
- [ ] Test database backups
- [ ] Set up monitoring/alerts
- [ ] Review security group rules
- [ ] Implement WordPress plugins for security
- [ ] Set up automatic updates

---

**Note**: This is a real infrastructure project with potential costs. Carefully monitor your AWS usage and billing.
