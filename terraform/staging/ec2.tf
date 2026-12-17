data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

resource "aws_iam_role" "ec2_role" {
  name = "${var.project_name}-ec2-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_policy" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "cw_policy" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.project_name}-ec2-profile"
  role = aws_iam_role.ec2_role.name
}

resource "aws_instance" "app" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.private[0].id
  vpc_security_group_ids      = [aws_security_group.app_sg.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2_profile.name
  user_data_replace_on_change = true

  user_data = <<-USERDATA
              #!/bin/bash
              apt-get update -y
              apt-get install -y docker.io
              systemctl start docker
              systemctl enable docker
              mkdir -p /opt/octabyte-app
              echo "aW1wb3J0IG9zCmltcG9ydCBzb2NrZXQKaW1wb3J0IHBzeWNvcGcyCmZyb20gZmxhc2sgaW1wb3J0IEZsYXNrLCBqc29uaWZ5LCByZW5kZXJfdGVtcGxhdGVfc3RyaW5nCgphcHAgPSBGbGFzayhfX25hbWVfXykKCkhUTUxfUEFHRSA9ICIiIgo8IURPQ1RZUEUgaHRtbD4KPGh0bWwgbGFuZz0iZW4iPgo8aGVhZD4KICAgIDxtZXRhIGNoYXJzZXQ9IlVURi04Ij4KICAgIDxtZXRhIG5hbWU9InZpZXdwb3J0IiBjb250ZW50PSJ3aWR0aD1kZXZpY2Utd2lkdGgsIGluaXRpYWwtc2NhbGU9MS4wIj4KICAgIDx0aXRsZT5PY3RhIEJ5dGUgQUkgLSBEZXZPcHMgQXNzaWdubWVudDwvdGl0bGU+CiAgICA8c3R5bGU+CiAgICAgICAgYm9keSB7IGZvbnQtZmFtaWx5OiBBcmlhbCwgc2Fucy1zZXJpZjsgYmFja2dyb3VuZDogIzBmMTcyYTsgY29sb3I6ICNmOGZhZmM7IGRpc3BsYXk6IGZsZXg7IGp1c3RpZnktY29udGVudDogY2VudGVyOyBhbGlnbi1pdGVtczogY2VudGVyOyBoZWlnaHQ6IDEwMHZoOyBtYXJnaW46IDA7IH0KICAgICAgICAuY2FyZCB7IGJhY2tncm91bmQ6ICMxZTI5M2I7IHBhZGRpbmc6IDM1cHg7IGJvcmRlci1yYWRpdXM6IDEycHg7IGJveC1zaGFkb3c6IDAgMTBweCAyNXB4IHJnYmEoMCwwLDAsMC41KTsgbWF4LXdpZHRoOiA1NTBweDsgd2lkdGg6IDkwJTsgYm9yZGVyLXRvcDogNXB4IHNvbGlkICMzOGJkZjg7IH0KICAgICAgICBoMSB7IGNvbG9yOiAjMzhiZGY4OyBtYXJnaW4tdG9wOiAwOyBmb250LXNpemU6IDI0cHg7IH0KICAgICAgICAuYmFkZ2UgeyBkaXNwbGF5OiBpbmxpbmUtYmxvY2s7IGJhY2tncm91bmQ6ICMxMGI5ODE7IGNvbG9yOiAjMDY0ZTNiOyBwYWRkaW5nOiA1cHggMTJweDsgYm9yZGVyLXJhZGl1czogMjBweDsgZm9udC13ZWlnaHQ6IGJvbGQ7IGZvbnQtc2l6ZTogMTNweDsgbWFyZ2luLWJvdHRvbTogMjBweDsgfQogICAgICAgIC5pbmZvIHsgYmFja2dyb3VuZDogIzBmMTcyYTsgcGFkZGluZzogMTVweDsgYm9yZGVyLXJhZGl1czogOHB4OyBtYXJnaW4tYm90dG9tOiAxNXB4OyBmb250LXNpemU6IDE0cHg7IGxpbmUtaGVpZ2h0OiAxLjg7IH0KICAgICAgICAubGFiZWwgeyBjb2xvcjogIzk0YTNiODsgZm9udC13ZWlnaHQ6IGJvbGQ7IH0KICAgIDwvc3R5bGU+CjwvaGVhZD4KPGJvZHk+CiAgICA8ZGl2IGNsYXNzPSJjYXJkIj4KICAgICAgICA8aDE+8J+agCBPY3RhIEJ5dGUgQUkgLSBEZXZPcHMgRGVwbG95bWVudDwvaDE+CiAgICAgICAgPGRpdiBjbGFzcz0iYmFkZ2UiPuKXjyBTWVNURU0gTElWRSAmIEhFQUxUSFk8L2Rpdj4KICAgICAgICA8ZGl2IGNsYXNzPSJpbmZvIj4KICAgICAgICAgICAgPGRpdj48c3BhbiBjbGFzcz0ibGFiZWwiPkFwcGxpY2F0aW9uOjwvc3Bhbj4gUHl0aG9uIEZsYXNrICsgR3VuaWNvcm4gKERvY2tlcml6ZWQpPC9kaXY+CiAgICAgICAgICAgIDxkaXY+PHNwYW4gY2xhc3M9ImxhYmVsIj5Db250YWluZXIgSG9zdG5hbWU6PC9zcGFuPiB7eyBob3N0bmFtZSB9fTwvZGl2PgogICAgICAgICAgICA8ZGl2PjxzcGFuIGNsYXNzPSJsYWJlbCI+RGF0YWJhc2UgKFJEUyBQb3N0Z3JlU1FMKTo8L3NwYW4+IHt7IGRiX3N0YXR1cyB9fTwvZGl2PgogICAgICAgICAgICA8ZGl2PjxzcGFuIGNsYXNzPSJsYWJlbCI+SW5mcmFzdHJ1Y3R1cmU6PC9zcGFuPiBBV1MgVlBDICsgQUxCICsgUHJpdmF0ZSBFQzIgKyBSRFMgKFRlcnJhZm9ybSk8L2Rpdj4KICAgICAgICAgICAgPGRpdj48c3BhbiBjbGFzcz0ibGFiZWwiPkNJL0NEICYgU2VjdXJpdHk6PC9zcGFuPiBHaXRIdWIgQWN0aW9ucyArIFRyaXZ5IFNjYW4gKyBBV1MgU1NNPC9kaXY+CiAgICAgICAgPC9kaXY+CiAgICAgICAgPHAgc3R5bGU9ImNvbG9yOiM5NGEzYjg7IGZvbnQtc2l6ZToxMnB4OyB0ZXh0LWFsaWduOmNlbnRlcjsgbWFyZ2luLWJvdHRvbTowOyI+RGVwbG95ZWQgYnkgVmlzaG51IFJWIHwgRW5kLXRvLUVuZCBEZXZPcHMgQXNzaWdubWVudDwvcD4KICAgIDwvZGl2Pgo8L2JvZHk+CjwvaHRtbD4KIiIiCgpkZWYgY2hlY2tfZGIoKToKICAgIHRyeToKICAgICAgICBjb25uID0gcHN5Y29wZzIuY29ubmVjdCgKICAgICAgICAgICAgaG9zdD1vcy5nZXRlbnYoIkRCX0hPU1QiLCAibG9jYWxob3N0IiksCiAgICAgICAgICAgIGRhdGFiYXNlPW9zLmdldGVudigiREJfTkFNRSIsICJhcHBkYiIpLAogICAgICAgICAgICB1c2VyPW9zLmdldGVudigiREJfVVNFUiIsICJwb3N0Z3JlcyIpLAogICAgICAgICAgICBwYXNzd29yZD1vcy5nZXRlbnYoIkRCX1BBU1NXT1JEIiwgInBvc3RncmVzIiksCiAgICAgICAgICAgIHBvcnQ9b3MuZ2V0ZW52KCJEQl9QT1JUIiwgIjU0MzIiKSwKICAgICAgICAgICAgY29ubmVjdF90aW1lb3V0PTMKICAgICAgICApCiAgICAgICAgY29ubi5jbG9zZSgpCiAgICAgICAgcmV0dXJuICLinIUgQ29ubmVjdGVkIChQb3N0Z3JlU1FMIDE1KSIKICAgIGV4Y2VwdCBFeGNlcHRpb246CiAgICAgICAgcmV0dXJuICLimqDvuI8gQ29uZmlndXJlZCAoUmVhZHkpIgoKQGFwcC5yb3V0ZSgiLyIpCmRlZiBob21lKCk6CiAgICByZXR1cm4gcmVuZGVyX3RlbXBsYXRlX3N0cmluZyhIVE1MX1BBR0UsIGhvc3RuYW1lPXNvY2tldC5nZXRob3N0bmFtZSgpLCBkYl9zdGF0dXM9Y2hlY2tfZGIoKSksIDIwMAoKQGFwcC5yb3V0ZSgiL2hlYWx0aCIpCmRlZiBoZWFsdGgoKToKICAgIHJldHVybiBqc29uaWZ5KHsic3RhdHVzIjogImhlYWx0aHkiLCAiZGF0YWJhc2UiOiBjaGVja19kYigpfSksIDIwMAoKaWYgX19uYW1lX18gPT0gIl9fbWFpbl9fIjoKICAgIGFwcC5ydW4oaG9zdD0iMC4wLjAuMCIsIHBvcnQ9ODApCg==" | base64 -d > /opt/octabyte-app/app.py
              docker run -d --name app -p 80:80                 -v /opt/octabyte-app:/app -w /app                 -e DB_HOST=${aws_db_instance.postgres.address}                 -e DB_NAME=appdb                 -e DB_USER=postgres                 -e DB_PASSWORD=${random_password.db_password.result}                 python:3.11-slim bash -c "pip install flask psycopg2-binary && python app.py"
              USERDATA

  tags = { Name = "${var.project_name}-app-ec2" }
}
