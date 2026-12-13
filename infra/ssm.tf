# Le role peut etre porte UNIQUEMENT par un serveur EC2
data "aws_iam_policy_document" "ec2_confiance" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ec2_ssm" {
  name               = "juice-ec2-ssm"
  description        = "Role du serveur Juice Shop : Session Manager uniquement"
  assume_role_policy = data.aws_iam_policy_document.ec2_confiance.json
}

# Droits minimaux fournis par AWS pour Session Manager
resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.ec2_ssm.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Le "porte-badge" qui attache le role au serveur
resource "aws_iam_instance_profile" "ec2_ssm" {
  name = "juice-ec2-ssm"
  role = aws_iam_role.ec2_ssm.name
}
