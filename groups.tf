resource "okta_group" "human_resources" {
  name        = "TF-Lab-Human-Resources"
  description = "Human Resources employees managed by Terraform"
}

resource "okta_group" "information_technology" {
  name        = "TF-Lab-Information-Technology"
  description = "Information Technology employees managed by Terraform"
}

resource "okta_group" "finance" {
  name        = "TF-Lab-Finance"
  description = "Finance employees managed by Terraform"
}

resource "okta_group" "sales" {
  name        = "TF-Lab-Sales"
  description = "Sales employees managed by Terraform"
}
