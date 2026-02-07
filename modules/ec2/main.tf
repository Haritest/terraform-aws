
resource "aws_instance" "this" {
  count         = var.instance_count
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-${count.index}"
  })

  provisioner "remote-exec" {
    inline = [
      "echo Environment: ${var.environment}",
      "sudo yum install -y nginx",
      "sudo systemctl start nginx"
    ]

    connection {
      type        = "ssh"
      user        = "ec2-user"
      private_key = file(var.private_key_path)
      host        = self.public_ip
    }
  }

  depends_on = [var.depends_on_resource]
}
