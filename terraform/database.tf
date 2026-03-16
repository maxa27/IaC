# PostgreSQL cluster
resource "yandex_mdb_postgresql_cluster" "redmine_db" {
  name        = "redmine-postgresql"
  environment = "PRODUCTION"
  network_id  = yandex_vpc_network.main.id

  config {
    version = "14"
    resources {
      resource_preset_id = "s2.micro"
      disk_type_id       = "network-ssd"
      disk_size          = 10
    }
  }

  host {
    zone             = var.yandex_zone
    subnet_id        = yandex_vpc_subnet.db_subnet.id
    assign_public_ip = false
  }

  security_group_ids = [yandex_vpc_security_group.db_sg.id]
}

# PostgreSQL database
resource "yandex_mdb_postgresql_database" "redmine" {
  cluster_id = yandex_mdb_postgresql_cluster.redmine_db.id
  name       = "redmine"
  owner      = yandex_mdb_postgresql_user.redmine.name

  lc_collate = "en_US.UTF-8"
  lc_type    = "en_US.UTF-8"
}

# PostgreSQL user
resource "yandex_mdb_postgresql_user" "redmine" {
  cluster_id = yandex_mdb_postgresql_cluster.redmine_db.id
  name       = "redmine"
  password   = var.db_password

  permission {
    database_name = yandex_mdb_postgresql_database.redmine.name
  }
}
