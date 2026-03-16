# VPC Network
resource "yandex_vpc_network" "main" {
  name        = "redmine-network"
  description = "Network for Redmine application"
}

# Subnet for web servers
resource "yandex_vpc_subnet" "web_subnet" {
  name           = "web-subnet"
  zone           = var.yandex_zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = ["10.0.1.0/24"]
}

# Subnet for database
resource "yandex_vpc_subnet" "db_subnet" {
  name           = "db-subnet"
  zone           = var.yandex_zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = ["10.0.2.0/24"]
}
