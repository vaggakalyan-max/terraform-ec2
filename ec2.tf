provider "aws" {
  region = "ap-south-1" #Mumbai Region and add your access keys
}
variable "sg_ports" {
  type    = list(number)
  default = [22, 80, 443]

}

resource "aws_security_group" "my-sg" {
  name        = "terraform-remote-exec-sg"
  description = "Security group for remote-exec example"
  dynamic "ingress" {
    for_each = var.sg_ports
    content {
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }
}

resource "aws_vpc_security_group_egress_rule" "allow_tls" {
  security_group_id = aws_security_group.my-sg.id
  ip_protocol      = "-1"
  cidr_ipv4        = "0.0.0.0/0"
  
}
resource "aws_instance" "EC2_with_ssh_login" {
  ami                    = "ami-0f9708d1cd2cfee41" #change according to your region
  instance_type          = "t2.micro"
  key_name               = "terraform-login" #create a key pair in AWS console and use the name here
  vpc_security_group_ids = [aws_security_group.my-sg.id]

  tags = {
    Name         = "EC2_with_ssh_login"
    creationDate = "date-${formatdate("DD-MM-YYYY", timestamp())}"
  }

  connection {
    type        = "ssh"
    user        = "ec2-user"
    private_key = file("./terraform-login.pem") #download your key pair from AWS console
    host        = self.public_ip
  }

  provisioner "remote-exec" {
    inline = [
      "sudo yum install httpd -y",
      "sudo systemctl start httpd",
      "sudo systemctl enable httpd",
      "echo '<h1> Welcome to Terraform EC2 Instance </h1>' | sudo tee /var/www/html/index.html",
    ]
  }
}

output "instance_public_ip" {
  value = aws_instance.EC2_with_ssh_login.public_ip
}