terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

locals {
  var = yamldecode(file("${path.module}/variables.yml"))

  kafka_vms         = { for k, v in local.var.vms : k => v if v.project == "kafka" }
  integrations_vms  = { for k, v in local.var.vms : k => v if v.project == "integrations" }
  observability_vms = { for k, v in local.var.vms : k => v if v.project == "observability" }

  kafka_data_vms         = { for k, v in local.kafka_vms : k => v if try(v.data_disk_gb, 0) > 0 }
  integrations_data_vms  = { for k, v in local.integrations_vms : k => v if try(v.data_disk_gb, 0) > 0 }
  observability_data_vms = { for k, v in local.observability_vms : k => v if try(v.data_disk_gb, 0) > 0 }
}

# =================== Providers (3 projetos) ===================
provider "google" {
  alias   = "kafka"
  project = local.var.project_kafka
  region  = local.var.region
  zone    = local.var.zone
}

provider "google" {
  alias   = "integrations"
  project = local.var.project_integrations
  region  = local.var.region
  zone    = local.var.zone
}

provider "google" {
  alias   = "observability"
  project = local.var.project_observability
  region  = local.var.region
  zone    = local.var.zone
}

# =================== Data: redes/subnets já existentes ===================
data "google_compute_network" "kafka_vpc" {
  provider = google.kafka
  name     = local.var.kafka_network_name
}

data "google_compute_subnetwork" "kafka_subnet" {
  provider = google.kafka
  name     = local.var.kafka_subnet_name
  region   = local.var.region
}

data "google_compute_network" "integrations_vpc" {
  provider = google.integrations
  name     = local.var.integrations_network_name
}

data "google_compute_subnetwork" "integrations_subnet" {
  provider = google.integrations
  name     = local.var.integrations_subnet_name
  region   = local.var.region
}

data "google_compute_network" "observability_vpc" {
  provider = google.observability
  name     = local.var.observability_network_name
}

data "google_compute_subnetwork" "observability_subnet" {
  provider = google.observability
  name     = local.var.observability_subnet_name
  region   = local.var.region
}

# =================== IPs internos fixos (reservas) ===================
resource "google_compute_address" "kafka_ips" {
  provider     = google.kafka
  for_each     = local.kafka_vms
  name         = "ip-${each.key}"
  region       = local.var.region
  address_type = "INTERNAL"
  subnetwork   = data.google_compute_subnetwork.kafka_subnet.self_link
  address      = each.value.ip
}

resource "google_compute_address" "integrations_ips" {
  provider     = google.integrations
  for_each     = local.integrations_vms
  name         = "ip-${each.key}"
  region       = local.var.region
  address_type = "INTERNAL"
  subnetwork   = data.google_compute_subnetwork.integrations_subnet.self_link
  address      = each.value.ip
}

resource "google_compute_address" "observability_ips" {
  provider     = google.observability
  for_each     = local.observability_vms
  name         = "ip-${each.key}"
  region       = local.var.region
  address_type = "INTERNAL"
  subnetwork   = data.google_compute_subnetwork.observability_subnet.self_link
  address      = each.value.ip
}

# =================== Discos de dados (opcional por VM) ===================
resource "google_compute_disk" "kafka_data_disks" {
  provider = google.kafka
  for_each = local.kafka_data_vms
  name     = "data-${each.key}"
  type     = try(each.value.data_disk_type, "pd-balanced")
  zone     = local.var.zone
  size     = each.value.data_disk_gb
}

resource "google_compute_disk" "integrations_data_disks" {
  provider = google.integrations
  for_each = local.integrations_data_vms
  name     = "data-${each.key}"
  type     = try(each.value.data_disk_type, "pd-balanced")
  zone     = local.var.zone
  size     = each.value.data_disk_gb
}

resource "google_compute_disk" "observability_data_disks" {
  provider = google.observability
  for_each = local.observability_data_vms
  name     = "data-${each.key}"
  type     = try(each.value.data_disk_type, "pd-balanced")
  zone     = local.var.zone
  size     = each.value.data_disk_gb
}

# =================== Instâncias ===================
resource "google_compute_instance" "kafka_vms" {
  provider     = google.kafka
  for_each     = local.kafka_vms
  name         = each.key
  machine_type = each.value.machine_type
  zone         = local.var.zone
  tags         = concat(["kafka-course"], try(each.value.tags, []))
  labels       = try(each.value.labels, {})

  boot_disk {
    initialize_params {
      image = "projects/${local.var.image_project}/global/images/family/${local.var.image_family}"
      size  = each.value.disk_gb
      type  = "pd-balanced"
    }
  }

  dynamic "attached_disk" {
    for_each = contains(keys(local.kafka_data_vms), each.key) ? [1] : []
    content {
      source      = google_compute_disk.kafka_data_disks[each.key].id
      device_name = "data"
      mode        = "READ_WRITE"
      # Para lab, costuma ser ok apagar junto com a VM:
      # auto_delete = true
    }
  }

  network_interface {
    network    = data.google_compute_network.kafka_vpc.self_link
    subnetwork = data.google_compute_subnetwork.kafka_subnet.self_link
    network_ip = google_compute_address.kafka_ips[each.key].address

    dynamic "access_config" {
      for_each = each.value.public_ip ? [1] : []
      content {}
    }
  }

  metadata_startup_script = try(local.var.startup_script, null)

  service_account {
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }
}

resource "google_compute_instance" "integrations_vms" {
  provider     = google.integrations
  for_each     = local.integrations_vms
  name         = each.key
  machine_type = each.value.machine_type
  zone         = local.var.zone
  tags         = concat(["kafka-course"], try(each.value.tags, []))
  labels       = try(each.value.labels, {})

  boot_disk {
    initialize_params {
      image = "projects/${local.var.image_project}/global/images/family/${local.var.image_family}"
      size  = each.value.disk_gb
      type  = "pd-balanced"
    }
  }

  dynamic "attached_disk" {
    for_each = contains(keys(local.integrations_data_vms), each.key) ? [1] : []
    content {
      source      = google_compute_disk.integrations_data_disks[each.key].id
      device_name = "data"
      mode        = "READ_WRITE"
      # auto_delete = true
    }
  }

  network_interface {
    network    = data.google_compute_network.integrations_vpc.self_link
    subnetwork = data.google_compute_subnetwork.integrations_subnet.self_link
    network_ip = google_compute_address.integrations_ips[each.key].address

    dynamic "access_config" {
      for_each = each.value.public_ip ? [1] : []
      content {}
    }
  }

  metadata_startup_script = try(local.var.startup_script, null)

  service_account {
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }
}

resource "google_compute_instance" "observability_vms" {
  provider     = google.observability
  for_each     = local.observability_vms
  name         = each.key
  machine_type = each.value.machine_type
  zone         = local.var.zone
  tags         = concat(["kafka-course"], try(each.value.tags, []))
  labels       = try(each.value.labels, {})

  boot_disk {
    initialize_params {
      image = "projects/${local.var.image_project}/global/images/family/${local.var.image_family}"
      size  = each.value.disk_gb
      type  = "pd-balanced"
    }
  }

  dynamic "attached_disk" {
    for_each = contains(keys(local.observability_data_vms), each.key) ? [1] : []
    content {
      source      = google_compute_disk.observability_data_disks[each.key].id
      device_name = "data"
      mode        = "READ_WRITE"
      # auto_delete = true
    }
  }

  network_interface {
    network    = data.google_compute_network.observability_vpc.self_link
    subnetwork = data.google_compute_subnetwork.observability_subnet.self_link
    network_ip = google_compute_address.observability_ips[each.key].address

    dynamic "access_config" {
      for_each = each.value.public_ip ? [1] : []
      content {}
    }
  }

  metadata_startup_script = try(local.var.startup_script, null)

  service_account {
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }
}

# =================== Outputs ===================
output "vm_internal_ips" {
  value = {
    kafka         = { for k, v in google_compute_instance.kafka_vms : k => v.network_interface[0].network_ip }
    integrations  = { for k, v in google_compute_instance.integrations_vms : k => v.network_interface[0].network_ip }
    observability = { for k, v in google_compute_instance.observability_vms : k => v.network_interface[0].network_ip }
  }
}

output "vm_external_ips" {
  value = {
    kafka = {
      for k, v in google_compute_instance.kafka_vms :
      k => try(v.network_interface[0].access_config[0].nat_ip, null)
    }
    integrations = {
      for k, v in google_compute_instance.integrations_vms :
      k => try(v.network_interface[0].access_config[0].nat_ip, null)
    }
    observability = {
      for k, v in google_compute_instance.observability_vms :
      k => try(v.network_interface[0].access_config[0].nat_ip, null)
    }
  }
}
