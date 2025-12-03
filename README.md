# To run terraform on this module


#If not already installed on your machine
- AWS CLI Install
  - https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html

- Brew tfenv install (you need to install Homebrew if brew command is not found. https://brew.sh/)
  - brew install tfenv
  - tfenv install 1.14.0
  - tfenv use 1.14.0


#Remote State Bucket

- max-poc
  - terraform-remote-state-
- max-sdlc
  - terraform-remote-state-
- max-uat
  - terraform-remote-state-
- max-cust
  - terraform-remote-state-


#Remote State Region

- us-east-1


#Environment

- NonProd
  - poc
  - sdlc
  - uat
- Prod
  - cust


#Directory to run Configuration

- cd into the application_base directory


#Configuration (ex. poc, paste and hit enter for each line below in terminal)

- terraform init
- terraform workspace list
- terraform workspace new poc (if proper environment is not created)
- terraform workspace select poc (if proper environment is not selected)
- terraform fmt
- terraform validate
- terraform plan (for default vars use "bash poc.sh")
- terraform apply (for default vars use "bash poc.sh apply")


#Running Locally (ex. poc)

#####1. Login to AWS https://tbm.awsapps.com/start#/ and under max-poc account click "Command line or Programmatic access"

#####2. In "Get credentials for AdministratorAccess", copy/paste the commands in terminal from "Option 1: Set AWS environment variables (Short-term credentials)" and hit enter

#####3. Run

- bash poc.sh
