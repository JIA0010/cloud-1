#!/bin/bash
set -e

# Cloud-1 Deployment Script
# This script automates the deployment of WordPress on AWS using Terraform and Ansible

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_NAME="cloud1"
ENVIRONMENT="${1:-production}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Functions
log_info() {
  echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
  echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
  echo -e "${RED}[ERROR]${NC} $1"
}

# Check prerequisites
check_prerequisites() {
  log_info "Checking prerequisites..."
  
  local required_tools=("terraform" "ansible" "aws" "jq")
  
  for tool in "${required_tools[@]}"; do
    if ! command -v "$tool" &> /dev/null; then
      log_error "$tool is not installed"
      exit 1
    fi
  done
  
  log_info "All prerequisites are met"
}

# Initialize Terraform
init_terraform() {
  log_info "Initializing Terraform..."
  cd "$SCRIPT_DIR"
  terraform init
  log_info "Terraform initialization completed"
}

# Plan Terraform
plan_terraform() {
  log_info "Planning Terraform deployment..."
  terraform plan -out=tfplan
  log_info "Terraform plan saved to tfplan"
}

# Apply Terraform
apply_terraform() {
  log_info "Applying Terraform configuration..."
  terraform apply tfplan
  log_info "Terraform deployment completed"
}

# Get EC2 instances and generate Ansible inventory
generate_ansible_inventory() {
  log_info "Generating Ansible inventory..."
  
  # Get EC2 instances
  INSTANCES=$(terraform output -json ec2_instance_ips)
  
  # Create inventory file
  cat > "$SCRIPT_DIR/ansible/inventory.ini" << EOF
[cloud1_servers]
EOF
  
  # Add each instance to inventory
  echo "$INSTANCES" | jq -r '.[]' | while read -r ip; do
    echo "$ip ansible_user=ubuntu ansible_private_key_file=~/.ssh/cloud1.pem" >> "$SCRIPT_DIR/ansible/inventory.ini"
  done
  
  # Add group variables
  cat >> "$SCRIPT_DIR/ansible/inventory.ini" << EOF

[cloud1_servers:vars]
ansible_python_interpreter=/usr/bin/python3
ansible_connection=ssh
ansible_port=22
deployment_dir=/opt/cloud1
mysql_root_password=\${MYSQL_ROOT_PASSWORD}
mysql_database=wordpress
mysql_user=wpuser
mysql_password=\${MYSQL_PASSWORD}
wordpress_title=Cloud-1 WordPress
wordpress_admin_user=admin
wordpress_admin_password=\${WORDPRESS_ADMIN_PASSWORD}
wordpress_admin_email=\${WORDPRESS_ADMIN_EMAIL}
domain_name=\${DOMAIN_NAME}
ssl_certificate_path=/etc/nginx/ssl/cert.pem
ssl_key_path=/etc/nginx/ssl/key.pem
EOF
  
  log_info "Ansible inventory generated"
}

# Prepare environment variables
prepare_environment() {
  log_info "Checking environment variables..."
  
  if [ ! -f "$SCRIPT_DIR/.env" ]; then
    log_warn ".env file not found. Creating from .env.example..."
    cp "$SCRIPT_DIR/.env.example" "$SCRIPT_DIR/.env"
    log_warn "Please update the .env file with your configuration"
    return 1
  fi
  
  # Source environment variables
  source "$SCRIPT_DIR/.env"
  
  log_info "Environment variables loaded"
  return 0
}

# Run Ansible playbook
run_ansible() {
  log_info "Running Ansible playbook..."
  
  # Wait for instances to be ready
  log_info "Waiting for instances to be ready..."
  sleep 30
  
  cd "$SCRIPT_DIR/ansible"
  
  # Run playbook with proper variables
  ansible-playbook \
    -i inventory.ini \
    -e "mysql_root_password=${MYSQL_ROOT_PASSWORD}" \
    -e "mysql_password=${MYSQL_PASSWORD}" \
    -e "wordpress_admin_password=${WORDPRESS_ADMIN_PASSWORD}" \
    -e "wordpress_admin_email=${WORDPRESS_ADMIN_EMAIL}" \
    -e "domain_name=${DOMAIN_NAME}" \
    playbook.yml
  
  log_info "Ansible playbook execution completed"
}

# Generate SSL certificates
generate_ssl_certificates() {
  log_info "Generating SSL certificates..."
  
  CERT_DIR="$SCRIPT_DIR/docker/nginx/ssl"
  mkdir -p "$CERT_DIR"
  
  # Generate self-signed certificate if not exists
  if [ ! -f "$CERT_DIR/cert.pem" ]; then
    openssl req -x509 -newkey rsa:4096 -keyout "$CERT_DIR/key.pem" \
      -out "$CERT_DIR/cert.pem" -days 365 -nodes \
      -subj "/C=JP/ST=Tokyo/L=Tokyo/O=Cloud1/CN=${DOMAIN_NAME}"
    
    log_info "Self-signed certificates generated"
    log_warn "For production, consider using Let's Encrypt certificates"
  fi
}

# Main deployment flow
main() {
  log_info "Starting Cloud-1 deployment..."
  
  # Check prerequisites
  check_prerequisites
  
  # Prepare environment
  if ! prepare_environment; then
    log_error "Environment setup failed. Please configure .env file."
    exit 1
  fi
  
  # Generate SSL certificates
  generate_ssl_certificates
  
  # Initialize and apply Terraform
  init_terraform
  plan_terraform
  
  # Ask for confirmation
  echo ""
  read -p "Do you want to apply Terraform configuration? (yes/no): " confirm
  if [ "$confirm" != "yes" ]; then
    log_error "Deployment cancelled"
    exit 1
  fi
  
  apply_terraform
  
  # Generate Ansible inventory
  generate_ansible_inventory
  
  # Run Ansible playbook
  log_info "Beginning Ansible deployment..."
  run_ansible
  
  log_info "Cloud-1 deployment completed successfully!"
  log_info "Access WordPress at: https://${DOMAIN_NAME}"
  log_info "Access PHPMyAdmin at: https://${DOMAIN_NAME}/phpmyadmin/"
}

# Execute main function
main "$@"
