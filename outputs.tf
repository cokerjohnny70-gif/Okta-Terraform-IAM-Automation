output "department_groups" {
  description = "Okta department groups managed by Terraform"
  value = {
    human_resources        = okta_group.human_resources.name
    information_technology = okta_group.information_technology.name
    finance                = okta_group.finance.name
    sales                  = okta_group.sales.name
  }
}

output "employee_accounts" {
  description = "Test employee accounts managed by Terraform"
  value = {
    for key, employee in okta_user.employees : key => {
      display_name = "${employee.first_name} ${employee.last_name}"
      login        = employee.login
      department   = employee.department
      title        = employee.title
      status       = employee.status
    }
  }
}

output "automation_summary" {
  description = "Summary of the Terraform IAM automation project"
  value = {
    number_of_groups    = 4
    number_of_employees = length(okta_user.employees)
    management_tool     = "Terraform"
    identity_platform   = "Okta"
  }
}
