terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_network" "app_net" {
  name = "app-network"
}

resource "docker_image" "nginx" {
  name         = "nginx:alpine"
  keep_locally = true
}

resource "docker_image" "alpine" {
  name         = "alpine:3.20"
  keep_locally = true
}

# Container 1: Nginx web server with bind-mounted index.html
resource "docker_container" "web" {
  name  = "web"
  image = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.app_net.name
  }

  volumes {
    host_path      = abspath("${path.module}/html/index.html")
    container_path = "/usr/share/nginx/html/index.html"
    read_only      = true
  }
}

# Container 2: Alpine test client (kept alive so docker exec works)
resource "docker_container" "test_client" {
  name    = "test-client"
  image   = docker_image.alpine.image_id
  command = ["tail", "-f", "/dev/null"]

  networks_advanced {
    name = docker_network.app_net.name
  }

  depends_on = [docker_container.web]
}
