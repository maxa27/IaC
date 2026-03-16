# Target group for web servers
resource "yandex_alb_target_group" "web_tg" {
  name = "web-target-group"

  dynamic "target" {
    for_each = yandex_compute_instance.web
    content {
      subnet_id  = yandex_vpc_subnet.web_subnet.id
      ip_address = target.value.network_interface.0.ip_address
    }
  }
}

# Backend group
resource "yandex_alb_backend_group" "web_bg" {
  name = "web-backend-group"

  http_backend {
    name             = "web-backend"
    weight           = 1
    port             = 3000
    target_group_ids = [yandex_alb_target_group.web_tg.id]

    load_balancing_config {
      panic_threshold = 50
    }

    healthcheck {
      timeout  = "1s"
      interval = "5s"

      http_healthcheck {
        path = "/"
      }
    }
  }
}

# HTTP router
resource "yandex_alb_http_router" "web_router" {
  name = "web-http-router"
}

# Virtual host
resource "yandex_alb_virtual_host" "web_vh" {
  name           = "web-virtual-host"
  http_router_id = yandex_alb_http_router.web_router.id

  route {
    name = "web-route"
    http_route {
      http_route_action {
        backend_group_id = yandex_alb_backend_group.web_bg.id
        timeout          = "60s"
      }
    }
  }
}

# Application Load Balancer
resource "yandex_alb_load_balancer" "web_alb" {
  name               = "web-load-balancer"
  network_id         = yandex_vpc_network.main.id
  security_group_ids = [yandex_vpc_security_group.alb_sg.id]

  allocation_policy {
    location {
      zone_id   = var.yandex_zone
      subnet_id = yandex_vpc_subnet.web_subnet.id
    }
  }

  # HTTP listener (redirect to HTTPS)
  listener {
    name = "http-listener"
    endpoint {
      address {
        external_ipv4_address {
        }
      }
      ports = [80]
    }
    http {
      redirects {
        http_to_https = true
      }
    }
  }

  # HTTPS listener
  # Note: You need to create a certificate in Yandex Certificate Manager
  # or provide a self-signed certificate for production use
  listener {
    name = "https-listener"
    endpoint {
      address {
        external_ipv4_address {
        }
      }
      ports = [443]
    }
    http {
      handler {
        http_router_id = yandex_alb_http_router.web_router.id
        # certificate_ids = [yandex_cm_certificate.web_cert.id]
      }
    }
  }
}

# Note: For production, use Yandex Certificate Manager to create a certificate
# Example (commented out, as it requires domain validation):
# resource "yandex_cm_certificate" "web_cert" {
#   name    = "web-certificate"
#   domains = ["your-domain.com"]
#
#   managed {
#     challenge_type = "DNS_CNAME"
#   }
# }
