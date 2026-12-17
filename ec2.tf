data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

locals {
  ansible_vars = {
    bucket       = aws_s3_bucket.files.bucket
    region       = var.aws_region
    db_host      = aws_db_instance.files.address
    db_pass      = var.db_password
    app_repo_url = var.app_repo_url
    app_version  = var.app_version
  }

  version_tags = {
    AppVersion   = var.app_version
    InfraVersion = var.infra_version
  }
}

# ---------- API: single instance ----------
resource "aws_launch_template" "api" {
  name_prefix            = "api-template-"
  image_id               = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.api.id]

  iam_instance_profile {
    name = aws_iam_instance_profile.api.name
  }

  user_data = base64encode(templatefile("${path.module}/bootstrap.sh.tftpl", {
    ssh_password   = var.ssh_password
    infra_repo_url = var.infra_repo_url
    infra_version  = var.infra_version
    extra_vars     = jsonencode(merge(local.ansible_vars, { server_role = "api" }))
  }))

  tag_specifications {
    resource_type = "instance"
    tags          = merge(local.version_tags, { Name = "api" })
  }
}

resource "aws_instance" "api" {
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.api.id]

  launch_template {
    id      = aws_launch_template.api.id
    version = aws_launch_template.api.latest_version
  }

  depends_on = [aws_route_table_association.public]

  # a new app/infra version means a new launch template version, so rebuild the instance
  lifecycle {
    replace_triggered_by = [aws_launch_template.api]
  }
}

# ---------- APP: launch template for the Auto Scaling group ----------
resource "aws_launch_template" "app" {
  name_prefix            = "app-template-"
  image_id               = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.app.id]

  iam_instance_profile {
    name = aws_iam_instance_profile.api.name
  }

  user_data = base64encode(templatefile("${path.module}/bootstrap.sh.tftpl", {
    ssh_password   = var.ssh_password
    infra_repo_url = var.infra_repo_url
    infra_version  = var.infra_version
    extra_vars     = jsonencode(merge(local.ansible_vars, { server_role = "app" }))
  }))

  tag_specifications {
    resource_type = "instance"
    tags          = merge(local.version_tags, { Name = "app" })
  }
}