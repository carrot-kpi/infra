resource "aws_iam_group" "services" {
  name = "services"
}

resource "aws_iam_user" "data_uploader" {
  name = "data-uploader"
}

resource "aws_iam_group_membership" "data_uploader_services" {
  name = "services-membership"

  users = [
    aws_iam_user.data_uploader.name
  ]

  group = aws_iam_group.services.name
}
