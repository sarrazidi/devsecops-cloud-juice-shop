data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "juice" {
  #checkov:skip=CKV_AWS_126:Monitoring detaille payant, monitoring de base suffisant pour un lab
  #checkov:skip=CKV2_AWS_41:Role IAM ajoute en semaine 5 (Session Manager)
  #checkov:skip=CKV_AWS_88:IP publique necessaire pour tester l'application (load balancer payant)
  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.juice.id]
  ebs_optimized          = true

  # CORRECTION 3 : disque chiffre
  root_block_device {
    volume_size = 8
    encrypted   = true
  }

  # CORRECTION 4 : IMDSv2 obligatoire (protege contre le vol d'identifiants par SSRF)
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  user_data = <<-SCRIPT
    #!/bin/bash
    dnf install -y docker
    systemctl enable --now docker
    fallocate -l 1G /swapfile && chmod 600 /swapfile && mkswap /swapfile && swapon /swapfile
    docker run -d --restart always -p 3000:3000 ghcr.io/sarrazidi/devsecops-cloud-juice-shop:latest
  SCRIPT

  tags = { Name = "juice-shop" }
}

output "adresse_juice_shop" {
  value = "http://${aws_instance.juice.public_ip}:3000"
}
