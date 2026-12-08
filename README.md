# AWS Production Infrastructure Foundation

## Business Case 1

NovaPay a fintech organization deploys its first containerized production application on AWS. In achieving this I had to first setup its netwoking infrastructure using  infrastructure as code configuration files to easily manage and deploy its application.

## Architecture - Phase 1

![Architecture diagram](architecture/nova-arch.png)

## Infrastructure

VPC/subnets/routing/NAT/IG

## Design Decisions

#### Why public/private/DB tiers exist:

1. Public subnets for internet facing infrastructure
2. Private subnets for internal application - ECS workloads and Database (RDS)

#### Why two AZs are used:

1. Reduces single point of failure
2. Higher reliability and resilience(fault tolerance)

#### Why modules are used:

1. Reusable across multiple environments
2. Testability
3. Easily version controlled

#### Why for_each was selected:

1. Reduces code redundancy and duplicity
2. Facilitate data manipulation easily

#### Why remote state is used:

1. Version control
2. CICD operation
3. Teams can easily access, share and modify state where necessary

## Repository Structure

terraform-aws-network

	|-----architecture

	|-----bootstrap-backend

	|-----environments

		|-----dev

	|-----modules

		|-----network

	|-----gitignore

	|-----readme

## Prerequisites

1. Install terraform
2. clone repo
3. setup virtual env
4. Run terraform init

## Security Considerations

Public subnet
↓
can route to Internet Gateway

Private application subnet
↓
does NOT route directly to Internet Gateway
↓
NAT provides outbound connectivity

Private database subnet
↓
does NOT have direct Internet routing

## Assets:

[vpc-assets](architecture/network_images/)

## Business case 2

Implement security controls based on two principles:

1. Network least privilege: Only explicitly authorized communication should be permitted.
2. IAM least privilege: AWS identities should receive only the permissions required to perform their responsibilities.

## Technical requirements

| ID      | Requirement                           | Acceptance Criteria                                    |
| ------- | ------------------------------------- | ------------------------------------------------------ |
| SEC-001 | ALB security group                    | Allow HTTPS from the internet                          |
| SEC-002 | Application security group            | Allow TCP 8000 only from the ALB                       |
| SEC-003 | Database security group               | Allow PostgreSQL 5432 only from the application        |
| SEC-004 | Restrict unnecessary outbound traffic | Explicitly define required egress                      |
| SEC-005 | ECS task execution role               | Allow ECS to pull images and publish logs              |
| SEC-006 | ECS application task role             | Establish a separate least-privilege identity          |
| SEC-007 | IAM trust policies                    | Allow only the appropriate AWS service to assume roles |
| SEC-008 | Terraform reusability                 | Implement reusable security and IAM modules            |
| SEC-009 | Validation                            | Verify policies, network rules, and Terraform plans    |
| SEC-010 | Documentation                         | Record architecture, decisions                         |

## Architecture - Phase 2

![Architecture](architecture/nova-security-arch.png)

### IAM role design

- ECS execution role.
  - Enables and facilitates actions such as writing logs to cloudwatch and pulling image from ECR
- ECS application task role.
  - Enables the novapay app to perform actions like read secrets or configs from other api services
- IAM trust policies.
  - Enables ECS iam role to assume other certain role - in this case sts needed to gain temporary credentials for downstream tasks
- IAM permission policies.
  - Defines the actions an existing role can actual perform or do.

### Business case 2 deliverable:

A reusable, Terraform-managed security foundation with three security groups, separate ECS IAM roles, validated access controls, and documented security decisions.

### Assets:

[iam assets](architecture/iam_security_images/)

## Business case 3

Implement the container artifact management infrastructure needed for a centralized, secure, versioned container image registry.

## Architecture - phase 3

![nova-ecr-arch](architecture/nova-ecr-arch.png)

## Technical requirements

| ID      | Business requirement       | Expected outcome                                   |
| ------- | -------------------------- | -------------------------------------------------- |
| ECR-001 | Private container registry | Terraform-managed ECR repository                   |
| ECR-002 | Containerize payment API   | Working Docker image                               |
| ECR-003 | Immutable image versions   | Prevent overwriting release tags                   |
| ECR-004 | Vulnerability scanning     | Scan images for known vulnerabilities              |
| ECR-005 | Image retention            | Automated lifecycle policy                         |
| ECR-006 | Encryption                 | ECR encryption at rest                             |
| ECR-007 | Least-privilege publishing | IAM policy restricted to designated repository     |
| ECR-008 | Traceability               | Version and Git commit tagging                     |
| ECR-009 | Validation                 | Verify push, scan configuration and image metadata |
| ECR-010 | Documentation              | Reproducible deployment and troubleshooting guide  |

### Immutability and encryption at rest

[ecr encryption and immutability declaration](modules/ecr/main.tf)

![img](architecture/ecr_images/encryption_at_rest_and_immutability.png)

### Image lifecycle policy

![ecr lifecycle policy](architecture/ecr_images/image_lifecycle_policy.png)

### Image vulnerability scanning outcome

![ecr vulnerability scan](architecture/ecr_images/image_vulnerability_scan.png)

## Business case 4

* To build a reusable Terraform module (ecs) that deploys the application securely into the existing private application subnets.

## Target architecture

![ECS architecture](architecture/nova-ecs-arch.png)

### Business requirements and acceptance criteria

| ID      | Requirement     | Acceptance criteria                     |
| ------- | --------------- | --------------------------------------- |
| ECS-001 | Cluster         | Terraform creates one ECS cluster       |
| ECS-002 | Task definition | Fargate,`awsvpc`networking            |
| ECS-003 | Container       | Uses the image published on ecr         |
| ECS-004 | Compute         | 0.25 vCPU, 512 MiB memory               |
| ECS-005 | Availability    | Service desired count of 2              |
| ECS-006 | Networking      | Private subnets, no public IP           |
| ECS-007 | Security        | Reuse application security group        |
| ECS-008 | IAM             | Reuse separate task and execution roles |
| ECS-009 | Logging         | CloudWatch Logs with retention          |
| ECS-010 | Recovery        | ECS replaces stopped or failed tasks    |
| ECS-011 | Deployment      | Controlled rolling deployments          |
| ECS-012 | Verification    | ECS events and log inspection           |
