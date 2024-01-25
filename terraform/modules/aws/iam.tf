resource "aws_iam_group" "services" {
  name = "services"
}

resource "aws_iam_user" "data_manager" {
  name = "data-manager"
}

resource "aws_iam_group_membership" "data_manager_services" {
  name = "services-membership"

  users = [
    aws_iam_user.data_manager.name
  ]

  group = aws_iam_group.services.name
}
