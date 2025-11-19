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
