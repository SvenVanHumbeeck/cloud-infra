
resource "aws_s3_bucket" "files" {
  bucket        = var.bucket_name
  force_destroy = true
}

resource "aws_db_instance" "files" {
  identifier             = "files-db"
  engine                 = "mysql"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  db_name                = "filesdb"
  username               = "admin"
  password               = var.db_password
  db_subnet_group_name   = aws_db_subnet_group.files.name
  vpc_security_group_ids = [aws_security_group.db.id]
  skip_final_snapshot    = true
}