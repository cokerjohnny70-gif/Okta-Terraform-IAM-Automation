# Okta Enterprise IAM Automation with Terraform

![Terraform](https://img.shields.io/badge/Terraform-1.15-7B42BC?logo=terraform)
![Okta](https://img.shields.io/badge/Okta-IAM-007DC1?logo=okta)
![Lifecycle](https://img.shields.io/badge/Identity%20Lifecycle-Joiner%20%7C%20Mover%20%7C%20Leaver-2E8B57)

## Project overview

This lab demonstrates how I used Terraform to automate identity and access management in Okta. I created department groups, provisioned fictional employee accounts, assigned users to the correct groups, and completed Joiner–Mover–Leaver lifecycle changes through Infrastructure as Code.

The final environment contains four department groups and nine managed identity records. A new IT employee was onboarded, an employee was transferred from Sales to Finance, and a departing employee was deprovisioned and removed from group access.

> All names and `example.com` addresses are fictional and were created only for this lab.

## Skills demonstrated

- Terraform provider configuration and state management
- Okta API authentication with environment variables
- Automated user and group provisioning
- Department-based group membership and RBAC concepts
- Joiner–Mover–Leaver identity lifecycle management
- Secure handling of API credentials
- Change review with `terraform plan`
- Configuration-drift validation
- Technical documentation and evidence collection

## Architecture

```mermaid
flowchart TD
    A["IAM administrator"] --> B["Terraform configuration"]
    B --> C["Okta Terraform provider"]
    C --> D["Okta tenant"]
    D --> E["Employee identities"]
    D --> F["Department groups"]
    F --> G["Group-based access"]
    B --> H["Terraform state"]
```

Terraform is the control layer for the lab. The configuration describes the intended identities, attributes, groups, and memberships; the Okta provider translates that desired state into API operations against the tenant.

## Repository structure

```text
Okta-Terraform-IAM-Automation/
├── assets/
│   ├── 01-terraform-initialized.png
│   ├── 02-okta-groups-created.png
│   ├── 03-group-apply-verification.png
│   ├── 04-user-provisioning-plan.png
│   ├── 05-users-created.png
│   ├── 06-group-memberships-applied.png
│   ├── 07-mover-profile-update.png
│   ├── 08-leaver-deprovisioned.png
│   ├── 09-employee-output-before-lifecycle.png
│   └── 10-final-drift-check-and-summary.png
├── .gitignore
├── groups.tf
├── main.tf
├── memberships.tf
├── outputs.tf
├── README.md
├── SECURITY.md
├── terraform.tfvars.example
└── users.tf
```

## 1. Terraform and provider initialization

I configured Terraform to use the official Okta provider and pinned the provider to a compatible version. I then ran `terraform init` to download the provider and prepare the working directory.

```hcl
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    okta = {
      source  = "okta/okta"
      version = "~> 6.13"
    }
  }
}

provider "okta" {}
```

![Terraform successfully initialized](assets/01-terraform-initialized.png)

### Why this matters to a business

Pinning the provider version makes deployments more predictable because every administrator or pipeline uses a compatible provider release. Initialization also creates a repeatable starting point, reducing the chance that identity changes depend on one person's computer or undocumented setup.

## 2. Secure Okta authentication

I kept the Okta API token outside the Terraform files and loaded the connection details as environment variables:

```bash
export OKTA_ORG_NAME="your-org-name"
export OKTA_BASE_URL="okta.com"
read -s OKTA_API_TOKEN
export OKTA_API_TOKEN
```

The token is intentionally excluded from this repository. Terraform state, local variable files, and plan files are also excluded by `.gitignore` because they may contain sensitive environment information.

## 3. Department group creation

I created four groups for Human Resources, Information Technology, Finance, and Sales. Each group has a clear description showing that Terraform manages it.

```hcl
resource "okta_group" "finance" {
  name        = "TF-Lab-Finance"
  description = "Finance employees managed by Terraform"
}
```

![Four Okta groups created](assets/02-okta-groups-created.png)

The Terraform apply output confirmed that the four group resources were created successfully.

![Terraform group apply and Okta verification](assets/03-group-apply-verification.png)

### Why this matters to a business

Department groups provide a scalable access model. Instead of granting an application or permission separately to every employee, the business can assign access to a group and manage employees through membership, which reduces repetitive work and inconsistent permissions.

## 4. Automated employee provisioning

Employee attributes were stored in a Terraform map. A single `okta_user` resource uses `for_each` to create every account, making the configuration easier to scale than writing a separate resource for each person.

```hcl
resource "okta_user" "employees" {
  for_each = local.employees

  first_name = each.value.first_name
  last_name  = each.value.last_name
  login      = each.value.email
  email      = each.value.email
  department = each.value.department
  title      = each.value.title
  status     = try(each.value.status, "STAGED")
}
```

Before making changes, I used `terraform plan` to review exactly what Terraform intended to create.

![Eight-user provisioning plan](assets/04-user-provisioning-plan.png)

The first apply created eight fictional employees in Okta. Accounts were initially staged so the lab did not send real activation messages or allow the test identities to sign in.

![Eight users created in Okta](assets/05-users-created.png)

### Why this matters to a business

Automated provisioning reduces manual data entry and helps ensure that identity attributes follow the same format. Consistent department and title values are especially important when access policies, group rules, reporting, or compliance reviews depend on those attributes.

## 5. Department-based group memberships

I used `okta_group_memberships` resources to connect each employee to the appropriate department. The code references Terraform-managed user and group IDs, so the assignments do not depend on manually copied Okta identifiers.

```hcl
resource "okta_group_memberships" "information_technology" {
  group_id = okta_group.information_technology.id

  users = [
    okta_user.employees["it01"].id,
    okta_user.employees["it02"].id,
    okta_user.employees["it03"].id
  ]
}
```

![Group memberships applied](assets/06-group-memberships-applied.png)

This design demonstrates the foundation of role-based access control: users receive department access through a group rather than through one-off direct assignments.

## 6. Joiner lifecycle process

For the Joiner scenario, I added Aiden Johnson as a new Security Analyst in Information Technology. Terraform created the new Okta identity and updated the IT group membership in the same reviewed change.

```hcl
it03 = {
  first_name = "Aiden"
  last_name  = "Johnson"
  email      = "tf.lab.it03@example.com"
  department = "Information Technology"
  title      = "Security Analyst"
}
```

The employee output below records the original population before all lifecycle updates and helps document how the environment changed during the project.

![Employee output before lifecycle completion](assets/09-employee-output-before-lifecycle.png)

## 7. Mover lifecycle process

For the Mover scenario, Noah Williams transferred from Sales to Finance and became a Revenue Analyst. I updated his identity attributes, removed him from the Sales group, and added him to the Finance group.

```hcl
sales01 = {
  first_name = "Noah"
  last_name  = "Williams"
  email      = "tf.lab.sales01@example.com"
  department = "Finance"
  title      = "Revenue Analyst"
}
```

![Mover profile update in Okta](assets/07-mover-profile-update.png)

### Why this matters to a business

Employees often change departments without leaving the company. Updating both the profile and group memberships helps prevent access accumulation, where a person keeps old permissions after changing roles; this supports least privilege and reduces segregation-of-duties risk.

## 8. Leaver lifecycle process

For the Leaver scenario, Isabella Martinez was marked `DEPROVISIONED` and removed from the Sales group. Her identity record was preserved for audit history, but Okta displayed the account as deactivated.

```hcl
sales02 = {
  first_name = "Isabella"
  last_name  = "Martinez"
  email      = "tf.lab.sales02@example.com"
  department = "Sales"
  title      = "Account Executive"
  status     = "DEPROVISIONED"
}
```

![Leaver deprovisioning verified in Okta](assets/08-leaver-deprovisioned.png)

### Why this matters to a business

Timely offboarding is one of the most important IAM controls because an unused account can become an unauthorized entry point. Removing group access and deactivating the identity limits that risk while keeping a record that security, audit, or HR teams may need later.

## 9. Final validation and drift check

After all lifecycle changes, I ran `terraform plan` again. Terraform reported no changes, confirming that the code, state, and Okta environment matched.

```text
No changes. Your infrastructure matches the configuration.
```

The final automation summary reported four groups and nine managed employee identities.

![Final no-change plan and automation summary](assets/10-final-drift-check-and-summary.png)

## Final lifecycle results

| Scenario | Employee | Terraform action | Business result |
|---|---|---|---|
| Joiner | Aiden Johnson | Created identity and updated IT membership | New employee received department-based access |
| Mover | Noah Williams | Updated profile and moved group membership | Old Sales access removed and Finance access assigned |
| Leaver | Isabella Martinez | Deprovisioned account and removed membership | Sign-in disabled while the identity record was preserved |

## How to run the lab

### Prerequisites

- Terraform 1.5 or later
- An Okta lab or developer tenant
- An Okta API token with permission to manage users and groups
- Git for version control

### Commands

```bash
git clone https://github.com/cokerjohnny70-gif/Okta-Terraform-IAM-Automation.git
cd Okta-Terraform-IAM-Automation

export OKTA_ORG_NAME="your-org-name"
export OKTA_BASE_URL="okta.com"
read -s OKTA_API_TOKEN
export OKTA_API_TOKEN

terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Only enter `yes` after reviewing the complete plan. Use a test tenant because applying this configuration creates and changes Okta resources.

## Security considerations

- API tokens are never stored in the Terraform code.
- Terraform state and local variable files are excluded from Git.
- All identities in this lab are fictional.
- Production implementations should use least-privilege service authentication, protected remote state, peer review, and an approval-controlled deployment pipeline.
- A production source-of-truth integration would normally receive employee events from an HR system rather than a manually maintained local map.

## What I learned

This project showed me how Terraform can manage identities as repeatable configuration instead of relying only on manual console work. I also practiced reviewing plans before changes, troubleshooting configuration syntax, validating the final state, and connecting technical IAM actions to business risks such as inconsistent access, privilege accumulation, and delayed offboarding.

## Author

**Johnny Young**  
Cybersecurity / Identity and Access Management Portfolio  
[GitHub Profile](https://github.com/cokerjohnny70-gif)
