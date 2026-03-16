# Security group for web servers
resource "yandex_vpc_security_group" "web_sg" {
  name        = "web-security-group"
  description = "Security group for web servers"
  network_id  = yandex_vpc_network.main.id

  # Allow incoming HTTP from ALB
  ingress {
    protocol       = "TCP"
    description    = "Allow HTTP from ALB"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 3000
  }

  # Allow SSH access
  ingress {
    protocol       = "TCP"
    description    = "Allow SSH"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 22
  }

  # Allow health checks from ALB
  ingress {
    protocol          = "TCP"
    description       = "Health checks from ALB"
    predefined_target = "loadbalancer_healthchecks"
    port              = 3000
  }

  # Allow all outgoing traffic
  egress {
    protocol       = "ANY"
    description    = "Allow all outgoing traffic"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# Security group for database
resource "yandex_vpc_security_group" "db_sg" {
  name        = "db-security-group"
  description = "Security group for PostgreSQL database"
  network_id  = yandex_vpc_network.main.id

  # Allow PostgreSQL from web servers
  ingress {
    protocol       = "TCP"
    description    = "Allow PostgreSQL from web subnet"
    v4_cidr_blocks = ["10.0.1.0/24"]
    port           = 6432
  }

  # Allow all outgoing traffic
  egress {
    protocol       = "ANY"
    description    = "Allow all outgoing traffic"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# Security group for ALB
resource "yandex_vpc_security_group" "alb_sg" {
  name        = "alb-security-group"
  description = "Security group for Application Load Balancer"
  network_id  = yandex_vpc_network.main.id

  # Allow HTTPS from internet
  ingress {
    protocol       = "TCP"
    description    = "Allow HTTPS"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 443
  }

  # Allow HTTP from internet (redirect to HTTPS)
  ingress {
    protocol       = "TCP"
    description    = "Allow HTTP"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 80
  }

  # Health checks
  ingress {
    protocol          = "TCP"
    description       = "Health checks"
    predefined_target = "loadbalancer_healthchecks"
  }

  # Allow all outgoing traffic
  egress {
    protocol       = "ANY"
    description    = "Allow all outgoing traffic"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}
