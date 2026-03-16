# Load Balancer IP address
output "load_balancer_ip" {
  description = "External IP address of the load balancer"
  value       = yandex_alb_load_balancer.web_alb.listener[0].endpoint[0].address[0].external_ipv4_address[0].address
}

# Web servers information
output "web_servers" {
  description = "Web servers information"
  value = {
    for instance in yandex_compute_instance.web :
    instance.name => {
      internal_ip = instance.network_interface.0.ip_address
      external_ip = instance.network_interface.0.nat_ip_address
    }
  }
}

# Database information
output "database_host" {
  description = "PostgreSQL database host"
  value       = yandex_mdb_postgresql_cluster.redmine_db.host.0.fqdn
}

output "database_name" {
  description = "PostgreSQL database name"
  value       = yandex_mdb_postgresql_database.redmine.name
}

output "database_user" {
  description = "PostgreSQL database user"
  value       = yandex_mdb_postgresql_user.redmine.name
}

# Connection string for Ansible
output "ansible_inventory" {
  description = "Ansible inventory data"
  value = {
    web_servers = [
      for instance in yandex_compute_instance.web :
      instance.network_interface.0.nat_ip_address
    ]
    db_host = yandex_mdb_postgresql_cluster.redmine_db.host.0.fqdn
    db_name = yandex_mdb_postgresql_database.redmine.name
    db_user = yandex_mdb_postgresql_user.redmine.name
  }
}
