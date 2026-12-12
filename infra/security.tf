variable "mon_ip" {
  description = "Mon adresse IP publique (dans terraform.tfvars, jamais publie)"
  type        = string
}

resource "aws_security_group" "juice" {
  name        = "juice-sg"
  description = "Pare-feu du serveur Juice Shop"
  vpc_id      = aws_vpc.main.id

  # CORRECTION 1 : plus de port 22 (administration par Session Manager en semaine 5)

  # CORRECTION 2 : application accessible uniquement depuis mon IP
  ingress {
    description = "Juice Shop depuis mon IP uniquement"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["${var.mon_ip}/32"]
  }

  # CORRECTION 5 : sortie limitee a HTTPS (Docker, mises a jour)
  egress {
    description = "HTTPS sortant uniquement"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
