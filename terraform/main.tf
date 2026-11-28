terraform {
  required_version = ">= 1.5"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
  
  backend "gcs" {
    bucket = "lab78-tf-state-illia-2026"
    prefix = "terraform/state"
  }
}

variable "project_id" {
  type = string
}

provider "google" {
  project = var.project_id
  region  = "europe-central2"
}

resource "google_compute_firewall" "web_app" {
  name          = "web-app"
  network       = "default"
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["web-app"]

  allow {
    protocol = "tcp"
    ports    = ["22", "80"]
  }
}

resource "google_compute_instance" "webapp_instance" {
  name         = "webapp-instance"
  machine_type = "e2-micro"
  zone         = "europe-central2-a"
  tags         = ["web-app"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    network = "default"
    access_config {}
  }
}

output "instance_public_ip" {
  value = google_compute_instance.webapp_instance.network_interface[0].access_config[0].nat_ip
}