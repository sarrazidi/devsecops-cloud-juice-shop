terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
  default_tags {
    tags = { Projet = "devsecops-cloud-juice-shop" }
  }
}

# 1. AWS fait confiance aux cartes d'identite (jetons) de GitHub
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

# 2. QUI peut utiliser le role : seulement mon depot, branche master
data "aws_iam_policy_document" "confiance" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:sarrazidi@279851883/devsecops-cloud-juice-shop@1489179622:ref:refs/heads/master"]
    }
  }
}

resource "aws_iam_role" "github_ci" {
  name                 = "github-ci-lecture-seule"
  description          = "Role du pipeline GitHub (OIDC), lecture seule"
  assume_role_policy   = data.aws_iam_policy_document.confiance.json
  max_session_duration = 3600
}

# 3. CE QUE le role peut faire : seulement LIRE (moindre privilege)
data "aws_iam_policy_document" "lecture" {
  #checkov:skip=CKV_AWS_356:Les actions ec2 Describe ne supportent pas la restriction par ressource, lecture seule
  statement {
    sid       = "LireLaConfigurationReseauEtServeurs"
    actions   = ["ec2:Describe*"]
    resources = ["*"]
  }
  statement {
    sid       = "LireImageAmazonLinux"
    actions   = ["ssm:GetParameter", "ssm:GetParameters"]
    resources = ["arn:aws:ssm:eu-north-1::parameter/aws/service/ami-amazon-linux-latest/*"]
  }
}

resource "aws_iam_role_policy" "lecture" {
  name   = "lecture-infra"
  role   = aws_iam_role.github_ci.id
  policy = data.aws_iam_policy_document.lecture.json
}

output "role_arn" {
  value = aws_iam_role.github_ci.arn
}
