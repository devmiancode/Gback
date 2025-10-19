#!/bin/bash

# Deploy script for Snowflake Terraform configuration
# Usage: ./scripts/deploy.sh [dev|prod] [plan|apply|destroy]

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if environment is provided
if [ -z "$1" ]; then
  echo -e "${RED}Error: Environment not specified${NC}"
  echo "Usage: ./scripts/deploy.sh [dev|prod] [plan|apply|destroy]"
  exit 1
fi

# Check if action is provided
if [ -z "$2" ]; then
  echo -e "${RED}Error: Action not specified${NC}"
  echo "Usage: ./scripts/deploy.sh [dev|prod] [plan|apply|destroy]"
  exit 1
fi

ENVIRONMENT=$1
ACTION=$2
TFVARS_FILE="environments/${ENVIRONMENT}/terraform.tfvars"

# Validate environment
if [ "$ENVIRONMENT" != "dev" ] && [ "$ENVIRONMENT" != "prod" ]; then
  echo -e "${RED}Error: Invalid environment. Use 'dev' or 'prod'${NC}"
  exit 1
fi

# Validate action
if [ "$ACTION" != "plan" ] && [ "$ACTION" != "apply" ] && [ "$ACTION" != "destroy" ]; then
  echo -e "${RED}Error: Invalid action. Use 'plan', 'apply', or 'destroy'${NC}"
  exit 1
fi

# Check if tfvars file exists
if [ ! -f "$TFVARS_FILE" ]; then
  echo -e "${RED}Error: Configuration file not found: $TFVARS_FILE${NC}"
  exit 1
fi

# Check for required environment variables
if [ -z "$TF_VAR_snowflake_account" ] || [ -z "$TF_VAR_snowflake_user" ] || [ -z "$TF_VAR_snowflake_password" ]; then
  echo -e "${YELLOW}Warning: Snowflake credentials not found in environment variables${NC}"
  echo "Please set the following environment variables:"
  echo "  export TF_VAR_snowflake_account='your_account'"
  echo "  export TF_VAR_snowflake_user='your_user'"
  echo "  export TF_VAR_snowflake_password='your_password'"
  echo ""
  read -p "Do you want to continue anyway? (y/N) " -n 1 -r
  echo
  if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    exit 1
  fi
fi

echo -e "${GREEN}Starting Terraform ${ACTION} for ${ENVIRONMENT} environment...${NC}"
echo ""

# Initialize Terraform if not already done
if [ ! -d ".terraform" ]; then
  echo -e "${YELLOW}Initializing Terraform...${NC}"
  terraform init
  echo ""
fi

# Execute the requested action
case $ACTION in
  plan)
    echo -e "${GREEN}Running Terraform plan...${NC}"
    terraform plan -var-file="$TFVARS_FILE" -out="${ENVIRONMENT}.tfplan"
    echo ""
    echo -e "${GREEN}Plan saved to ${ENVIRONMENT}.tfplan${NC}"
    echo "To apply this plan, run: terraform apply ${ENVIRONMENT}.tfplan"
    ;;

  apply)
    echo -e "${GREEN}Running Terraform apply...${NC}"
    if [ -f "${ENVIRONMENT}.tfplan" ]; then
      terraform apply "${ENVIRONMENT}.tfplan"
      rm "${ENVIRONMENT}.tfplan"
    else
      if [ "$ENVIRONMENT" = "prod" ]; then
        echo -e "${YELLOW}WARNING: You are about to apply changes to PRODUCTION${NC}"
        read -p "Are you sure you want to continue? (yes/N) " -r
        echo
        if [[ ! $REPLY = "yes" ]]; then
          echo "Cancelled."
          exit 0
        fi
      fi
      terraform apply -var-file="$TFVARS_FILE"
    fi
    echo ""
    echo -e "${GREEN}Apply completed successfully!${NC}"
    ;;

  destroy)
    echo -e "${RED}WARNING: You are about to DESTROY resources in ${ENVIRONMENT}${NC}"
    if [ "$ENVIRONMENT" = "prod" ]; then
      echo -e "${RED}THIS IS PRODUCTION! All data will be lost!${NC}"
    fi
    read -p "Type 'yes' to confirm destruction: " -r
    echo
    if [[ ! $REPLY = "yes" ]]; then
      echo "Cancelled."
      exit 0
    fi
    terraform destroy -var-file="$TFVARS_FILE"
    echo ""
    echo -e "${GREEN}Destroy completed${NC}"
    ;;
esac

echo ""
echo -e "${GREEN}Done!${NC}"
