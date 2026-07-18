locals {
  employees = {
    hr01 = {
      first_name = "Olivia"
      last_name  = "Carter"
      email      = "tf.lab.hr01@example.com"
      department = "Human Resources"
      title      = "HR Specialist"
    }
    hr02 = {
      first_name = "Daniel"
      last_name  = "Brooks"
      email      = "tf.lab.hr02@example.com"
      department = "Human Resources"
      title      = "HR Analyst"
    }
    it01 = {
      first_name = "Marcus"
      last_name  = "Reed"
      email      = "tf.lab.it01@example.com"
      department = "Information Technology"
      title      = "Systems Administrator"
    }
    it02 = {
      first_name = "Sophia"
      last_name  = "Nguyen"
      email      = "tf.lab.it02@example.com"
      department = "Information Technology"
      title      = "IAM Analyst"
    }
    finance01 = {
      first_name = "Ethan"
      last_name  = "Walker"
      email      = "tf.lab.finance01@example.com"
      department = "Finance"
      title      = "Financial Analyst"
    }
    finance02 = {
      first_name = "Maya"
      last_name  = "Patel"
      email      = "tf.lab.finance02@example.com"
      department = "Finance"
      title      = "Accountant"
    }
    sales01 = {
      first_name = "Noah"
      last_name  = "Williams"
      email      = "tf.lab.sales01@example.com"
      department = "Finance"
      title      = "Revenue Analyst"
    }
    sales02 = {
      first_name = "Isabella"
      last_name  = "Martinez"
      email      = "tf.lab.sales02@example.com"
      department = "Sales"
      title      = "Account Executive"
      status     = "DEPROVISIONED"
    }
    it03 = {
      first_name = "Aiden"
      last_name  = "Johnson"
      email      = "tf.lab.it03@example.com"
      department = "Information Technology"
      title      = "Security Analyst"
    }
  }
}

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
