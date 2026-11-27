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

# Custom image, built beforehand with: docker build -t custom-nginx:latest .
data "docker_image" "web" {
  name = "custom-nginx:latest"
}

resource "docker_image" "alpine" {
  name         = "alpine:3.20"
  keep_locally = true
}

resource "docker_container" "web" {
  name  = "web"
  image = data.docker_image.web.id

  networks_advanced {
    name = docker_network.app_net.name
  }
}

resource "docker_container" "test_client" {
  name    = "test-client"
  image   = docker_image.alpine.image_id
  command = ["tail", "-f", "/dev/null"]

  networks_advanced {
    name = docker_network.app_net.name
  }

  depends_on = [docker_container.web]
}
