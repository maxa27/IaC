# Service account for VM instances
resource "yandex_iam_service_account" "vm_sa" {
  name        = "vm-service-account"
  description = "Service account for VM instances"
}

# Web server instances
resource "yandex_compute_instance" "web" {
  count = var.instance_count
  name  = "web-server-${count.index + 1}"
  zone  = var.yandex_zone

  resources {
    cores         = 2
    memory        = 4
    core_fraction = 100
  }

  boot_disk {
    initialize_params {
      image_id = var.vm_image_id
      size     = 20
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.web_subnet.id
    security_group_ids = [yandex_vpc_security_group.web_sg.id]
    nat                = true
  }

  metadata = {
    ssh-keys = "ubuntu:${var.ssh_public_key}"
    user-data = templatefile("${path.module}/cloud-init.yaml", {
      ssh_public_key = var.ssh_public_key
    })
  }

  scheduling_policy {
    preemptible = false
  }
}
