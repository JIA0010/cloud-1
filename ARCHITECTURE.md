# Cloud-1 Project Architecture

## Project Structure

```
cloud-1/
├── terraform/
│   ├── main.tf              # Main Terraform configuration (variables, outputs)
│   ├── provider.tf          # AWS provider settings
│   ├── vpc.tf               # VPC, subnets, routing, internet gateway
│   ├── ec2.tf               # EC2 instances, security groups, IAM roles
│   ├── terraform.tfstate    # Terraform state file (do not commit)
│   └── terraform.tfstate.backup
│
├── ansible/
│   ├── playbook.yml         # Main Ansible playbook
│   ├── inventory.ini        # Dynamic inventory (auto-populated by deploy script)
│   ├── env.j2               # Environment template
│   └── templates/
│       └── docker-compose.service.j2  # Systemd service template
│
├── docker/
│   ├── nginx/
│   │   ├── nginx.conf       # Nginx main config
│   │   ├── conf.d/
│   │   │   └── default.conf # Nginx server blocks
│   │   └── ssl/
│   │       ├── cert.pem     # SSL certificate (auto-generated)
│   │       └── key.pem      # SSL private key (auto-generated)
│   │
│   ├── mysql/
│   │   └── my.cnf           # MySQL configuration
│   │
│   ├── wordpress/
│   │   └── uploads.ini      # PHP configuration
│   │
│   └── phpmyadmin/
│       └── config.user.inc.php  # PHPMyAdmin configuration
│
├── scripts/
│   ├── deploy.sh            # Main deployment script
│   ├── init.sh              # EC2 instance initialization (runs via user_data)
│   └── backup.sh            # Backup database and files
│
├── docker-compose.yml       # Multi-container definition
│
├── README.md                # English documentation
├── SETUP_JA.md              # 日本語セットアップガイド
├── QUICKSTART.md            # Quick start guide
├── ARCHITECTURE.md          # This file
├── .env                     # Environment variables (LOCAL ONLY)
├── .env.example             # Environment template
├── .gitignore               # Git ignore rules
└── .git/                    # Git repository
```

## Infrastructure Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         AWS Cloud                           │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌────────────────────────────────────────────────────────┐  │
│  │                    VPC (10.0.0.0/16)                   │  │
│  │  ┌──────────────────────────────────────────────────┐  │  │
│  │  │   Public Subnet 1a (10.0.1.0/24)                 │  │  │
│  │  │  ┌────────────────────────────────────────────┐  │  │  │
│  │  │  │  EC2 Instance (Ubuntu 20.04 LTS)           │  │  │  │
│  │  │  │  ┌──────────────────────────────────────┐  │  │  │  │
│  │  │  │  │   Docker Host                         │  │  │  │  │
│  │  │  │  │ ┌────────────────────────────────┐  │  │  │  │  │
│  │  │  │  │ │     Docker Network             │  │  │  │  │  │
│  │  │  │  │ │ (172.20.0.0/16)                │  │  │  │  │  │
│  │  │  │  │ │                                │  │  │  │  │  │
│  │  │  │  │ │ ┌──────────────────────────┐  │  │  │  │  │  │
│  │  │  │  │ │ │  Nginx Container         │  │  │  │  │  │  │
│  │  │  │  │ │ │  Port: 80, 443          │  │  │  │  │  │  │
│  │  │  │  │ │ │  ├─ HTTP → HTTPS        │  │  │  │  │  │  │
│  │  │  │  │ │ │  ├─ SSL/TLS             │  │  │  │  │  │  │
│  │  │  │  │ │ │  └─ Proxy to WordPress  │  │  │  │  │  │  │
│  │  │  │  │ │ └──────────────────────────┘  │  │  │  │  │  │
│  │  │  │  │ │                                │  │  │  │  │  │
│  │  │  │  │ │ ┌──────────────────────────┐  │  │  │  │  │  │
│  │  │  │  │ │ │  WordPress Container     │  │  │  │  │  │  │
│  │  │  │  │ │ │  PHP-FPM                │  │  │  │  │  │  │
│  │  │  │  │ │ │  Port: 9000             │  │  │  │  │  │  │
│  │  │  │  │ │ └──────────────────────────┘  │  │  │  │  │  │
│  │  │  │  │ │                                │  │  │  │  │  │
│  │  │  │  │ │ ┌──────────────────────────┐  │  │  │  │  │  │
│  │  │  │  │ │ │  MySQL Container         │  │  │  │  │  │  │
│  │  │  │  │ │ │  Database Server         │  │  │  │  │  │  │
│  │  │  │  │ │ │  Port: 3306              │  │  │  │  │  │  │
│  │  │  │  │ │ │  (Not exposed)           │  │  │  │  │  │  │
│  │  │  │  │ │ └──────────────────────────┘  │  │  │  │  │  │
│  │  │  │  │ │                                │  │  │  │  │  │
│  │  │  │  │ │ ┌──────────────────────────┐  │  │  │  │  │  │
│  │  │  │  │ │ │  PHPMyAdmin Container    │  │  │  │  │  │  │
│  │  │  │  │ │ │  Nginx Proxy             │  │  │  │  │  │  │
│  │  │  │  │ │ │  Port: 8080              │  │  │  │  │  │  │
│  │  │  │  │ │ │  Path: /phpmyadmin       │  │  │  │  │  │  │
│  │  │  │  │ │ └──────────────────────────┘  │  │  │  │  │  │
│  │  │  │  │ │                                │  │  │  │  │  │
│  │  │  │  │ └────────────────────────────┘  │  │  │  │  │  │
│  │  │  │  │  Docker Volumes                 │  │  │  │  │  │
│  │  │  │  │  ├─ mysql_data (Database)       │  │  │  │  │  │
│  │  │  │  │  ├─ wordpress_data (App)        │  │  │  │  │  │
│  │  │  │  │  └─ phpmyadmin_data (Sessions)  │  │  │  │  │  │
│  │  │  │  └──────────────────────────────────┘  │  │  │  │  │
│  │  │  │                                         │  │  │  │  │
│  │  │  │  Security Group:                       │  │  │  │  │
│  │  │  │  ├─ Inbound: SSH (22)                 │  │  │  │  │
│  │  │  │  ├─ Inbound: HTTP (80)                │  │  │  │  │
│  │  │  │  ├─ Inbound: HTTPS (443)              │  │  │  │  │
│  │  │  │  └─ Outbound: All traffic             │  │  │  │  │
│  │  │  └────────────────────────────────────────┘  │  │  │  │
│  │  │                                                 │  │  │
│  │  │   EBS Volume (20GB gp3)                       │  │  │
│  │  │   └─ Root filesystem                         │  │  │
│  │  └──────────────────────────────────────────────┘  │  │
│  │                                                       │  │
│  │  ┌──────────────────────────────────────────────┐  │  │
│  │  │   Private Subnet 1a (10.0.10.0/24)           │  │  │
│  │  │   (Reserved for future database replication) │  │  │
│  │  └──────────────────────────────────────────────┘  │  │
│  └────────────────────────────────────────────────────┘  │
│                                                             │
│  Internet Gateway (IGW)                                   │
│  └─ Routes public traffic to/from the internet           │
│                                                             │
└─────────────────────────────────────────────────────────────┘

External Internet
│
├─ HTTP (80) ──────────┐
│                      ↓
├─ HTTPS (443) ──→ Security Group
│                      ↓
└─ SSH (22) ───────→ EC2 Instance
                       │
                       ↓
                  Nginx Container
                       │
                  ┌────┴────┬────────────┐
                  ↓         ↓            ↓
            WordPress   PHPMyAdmin   Static Files
                  │         │
                  └────┬────┘
                       ↓
                  MySQL Database
```

## Data Flow

### Request Flow
```
1. User Browser
   ↓
2. DNS resolves domain to EC2 public IP
   ↓
3. HTTPS request to Nginx (port 443)
   ↓
4. Nginx validates SSL certificate
   ↓
5. Routes to appropriate backend:
   a) WordPress requests → PHP-FPM container
   b) PHPMyAdmin requests → PHPMyAdmin container
   c) Static files → Serve from cache
   ↓
6. If needed, connects to MySQL container
   ↓
7. Response sent back to user
```

### Data Persistence
```
┌─────────────────────────────────────┐
│   Docker Named Volumes              │
│                                     │
│   mysql_data/                       │
│   ├─ /var/lib/mysql                │
│   └─ Database files (persistent)   │
│                                     │
│   wordpress_data/                   │
│   ├─ /var/www/html                 │
│   └─ WordPress files, uploads       │
│       (persistent)                   │
│                                     │
│   phpmyadmin_data/                  │
│   └─ Session data (persistent)      │
│                                     │
└─────────────────────────────────────┘
        ↓ (survives)
   Container restart
   Server reboot
   Docker updates
```

## Deployment Process

```
┌──────────────────────────┐
│   Local Machine          │
│  ├─ Terraform            │
│  ├─ Ansible              │
│  └─ AWS Credentials      │
└──────────────┬───────────┘
               │
               ↓
    ┌──────────────────────┐
    │   AWS Resources      │
    │  ├─ VPC Creation     │
    │  ├─ Subnet Creation  │
    │  ├─ IGW Setup        │
    │  ├─ SG Configuration │
    │  └─ AMI Selection    │
    └──────────┬───────────┘
               │
               ↓
    ┌──────────────────────┐
    │   EC2 Launch         │
    │  └─ Run user_data    │
    │     (init.sh)        │
    └──────────┬───────────┘
               │
               ↓
    ┌──────────────────────┐
    │   System Setup       │
    │  ├─ Update packages  │
    │  ├─ Install Docker   │
    │  ├─ Install Ansible  │
    │  └─ Install Python   │
    └──────────┬───────────┘
               │
               ↓
    ┌──────────────────────┐
    │   Ansible Execution  │
    │  ├─ Deploy files     │
    │  ├─ Generate .env    │
    │  ├─ Copy configs     │
    │  └─ Start containers │
    └──────────┬───────────┘
               │
               ↓
    ┌──────────────────────┐
    │   Docker Startup     │
    │  ├─ Build networks   │
    │  ├─ Create volumes   │
    │  ├─ Start MySQL      │
    │  ├─ Start WordPress  │
    │  ├─ Start Nginx      │
    │  └─ Start PHPMyAdmin │
    └──────────┬───────────┘
               │
               ↓
    ┌──────────────────────┐
    │   Ready to Use       │
    │  └─ WordPress ready  │
    └──────────────────────┘
```

## Security Architecture

```
┌─────────────────────────────────────────────────────┐
│                  Security Layers                    │
├─────────────────────────────────────────────────────┤
│                                                      │
│  1. Network Level                                   │
│     ├─ AWS Security Group (Firewall)                │
│     ├─ Restricted inbound ports                     │
│     │  └─ 22 (SSH), 80 (HTTP), 443 (HTTPS) only     │
│     └─ Outbound internet via IGW                    │
│                                                      │
│  2. Transport Level                                 │
│     ├─ SSL/TLS Encryption (HTTPS)                   │
│     ├─ HTTP → HTTPS Redirection                     │
│     └─ Certificate pinning possible                 │
│                                                      │
│  3. Container Level                                 │
│     ├─ Container isolation                          │
│     ├─ Minimal attack surface                       │
│     ├─ No direct DB access (internal network)       │
│     └─ User namespace isolation                     │
│                                                      │
│  4. Application Level                               │
│     ├─ WordPress security headers                   │
│     ├─ HSTS (HTTP Strict Transport Security)        │
│     ├─ X-Frame-Options (Clickjacking protection)    │
│     ├─ X-Content-Type-Options (MIME type sniffing)  │
│     └─ Security.txt configuration                   │
│                                                      │
│  5. Data Level                                      │
│     ├─ Database credentials in .env (not committed) │
│     ├─ Sensitive files ignored by git               │
│     ├─ SSL-protected backups                        │
│     └─ Persistent volumes encrypted (optional)      │
│                                                      │
└─────────────────────────────────────────────────────┘
```

## Service Dependencies

```
            ┌────────────────┐
            │    Internet    │
            └────────┬───────┘
                     │
                     ↓
            ┌────────────────┐
            │  Nginx/SSL     │ ←─ Depends on SSL certs
            └────────┬───────┘
                     │
            ┌────────┴────────┐
            ↓                 ↓
    ┌──────────────┐  ┌──────────────┐
    │  WordPress   │  │  PHPMyAdmin  │
    │  (PHP-FPM)   │  │  (Web UI)    │
    └──────┬───────┘  └──────┬───────┘
           │                 │
           └────────┬────────┘
                    ↓
           ┌────────────────┐
           │  MySQL Server  │
           └────────┬───────┘
                    │
            ┌───────┴────────┐
            ↓                ↓
    ┌──────────────┐  ┌──────────────┐
    │ mysql_data   │  │ phpmyadmin_  │
    │ (volume)     │  │ data (volume)│
    └──────────────┘  └──────────────┘
```

## Auto-Recovery Mechanism

```
Server Restart
    ↓
Linux boot
    ↓
Systemd startup services
    ↓
Docker daemon starts
    ↓
docker-compose.service triggers
    ↓
docker-compose up -d
    ↓
Load docker-compose.yml
    ↓
┌─────────────────────────────────────┐
│   Container Startup Order:          │
│   1. Network bridge created         │
│   2. Volumes mounted/created        │
│   3. MySQL container starts first   │
│   4. WordPress depends on MySQL     │
│   5. Nginx depends on WordPress     │
│   6. PHPMyAdmin depends on MySQL    │
│                                      │
│   Healthchecks verify readiness     │
│   Services auto-restart if fail     │
└─────────────────────────────────────┘
    ↓
WordPress fully operational
```

---

This architecture ensures:
- ✅ **High availability**: Services auto-restart
- ✅ **Security**: Layered security approach
- ✅ **Scalability**: Can add more instances
- ✅ **Maintainability**: Infrastructure as code
- ✅ **Reliability**: Persistent data storage
- ✅ **Performance**: Docker container efficiency
