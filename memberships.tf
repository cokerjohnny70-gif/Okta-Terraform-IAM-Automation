resource "okta_group_memberships" "human_resources" {
  group_id = okta_group.human_resources.id
  users = [
    okta_user.employees["hr01"].id,
    okta_user.employees["hr02"].id
  ]
}

resource "okta_group_memberships" "information_technology" {
  group_id = okta_group.information_technology.id
  users = [
    okta_user.employees["it01"].id,
    okta_user.employees["it02"].id,
    okta_user.employees["it03"].id
  ]
}

resource "okta_group_memberships" "finance" {
  group_id = okta_group.finance.id
  users = [
    okta_user.employees["finance01"].id,
    okta_user.employees["finance02"].id,
    okta_user.employees["sales01"].id
  ]
}

resource "okta_group_memberships" "sales" {
  group_id = okta_group.sales.id
  users    = []
}
