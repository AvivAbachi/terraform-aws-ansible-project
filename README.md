# Terraform AWS Product Manager

A small product-management application paired with infrastructure-as-code experiments. The local stack is ready to run with Docker Compose; the Terraform and Ansible directories document the in-progress AWS deployment work.

## What is included

- A static Nginx frontend for viewing, adding, refreshing, and deleting products.
- An Express API backed by a JSON file through LowDB.
- Docker Compose configuration for local development with persistent backend data.
- Terraform configuration for an AWS VPC, subnets, NAT gateways, EC2 instances, an Application Load Balancer, ECR, IAM, and generated SSH key material.
- An Ansible bootstrap playbook and an Amazon Linux initialization script.

## Run locally

### Prerequisites

- Docker Desktop (or Docker Engine) with Docker Compose v2

From the repository root, build and start the application:

```bash
docker compose -f docker-compose.dev.yml up --build
```

Open the frontend at <http://localhost:8081>. The API is available at <http://localhost:8080>.

To stop the stack, press `Ctrl+C`. To stop it and remove the named data volume:

```bash
docker compose -f docker-compose.dev.yml down -v
```

Product data is stored in the `project-terraform-aws-data` Docker volume, so it remains available across normal container restarts.

## API

The backend accepts and returns JSON.

| Method | Path | Description |
| --- | --- | --- |
| `GET` | `/` | List all products. |
| `POST` | `/` | Add a product with a JSON body such as `{ "title": "Notebook", "price": 12.5 }`. |
| `DELETE` | `/` | Delete every product whose title matches the supplied JSON body, for example `{ "title": "Notebook" }`. |
| `GET` | `/health` | Return the service health status. |

`POST /` requires a non-empty string `title` and a numeric `price`; invalid input returns HTTP 400.

## Project layout

```text
frontend/   Browser application and Nginx image
backend/    Express and LowDB API service
terraform/  AWS infrastructure configuration and modules
ansible/    Inventory and installation/deployment playbooks
docker-compose.dev.yml  Local two-service development stack
```

## Infrastructure status

The `terraform/` and `ansible/` directories are an infrastructure scaffold, not a documented production deployment path yet. In particular, the Terraform Application Load Balancer and target-group configuration use port `3000`, while the backend container listens on port `8080`; EC2 instances also do not currently contain container deployment configuration. Resolve those gaps before running `terraform apply` for an application deployment.

Terraform may create state files and an `aws-key.pem` private key in `terraform/modules/`. Those files are intentionally ignored by Git and must be kept private. AWS credentials and any local Terraform environment files must likewise never be committed.

## Reference

The original lab brief is available in the [AWS + Terraform + Ansible mini-project](https://github.com/YakirBar/aws-public-labs/blob/main/%F0%9F%9A%80%20Mini%20Project%20%E2%80%93%20AWS%20%2B%20Terraform%20%2B%20Ansible.md) repository.
