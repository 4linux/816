terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.10"
    }
  }
}

locals {
  var = yamldecode(file("${path.module}/variables.yml"))

  # CIDRs das 3 subnets (usado para SSH/ICMP entre projetos via peering)
  all_cidrs = [
    local.var.kafka_subnet_cidr,
    local.var.integrations_subnet_cidr,
    local.var.observability_subnet_cidr,
  ]

  kafka_cidr         = local.var.kafka_subnet_cidr
  integrations_cidr  = local.var.integrations_subnet_cidr
  observability_cidr = local.var.observability_subnet_cidr

  metric_server_ip = local.var.metric_server_ip

  expose_dashboards = try(local.var.expose_dashboards_to_internet, false)
  external_source_ranges = try(local.var.external_source_ranges, ["0.0.0.0/0"])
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

# =================== VPCs ===================
resource "google_compute_network" "kafka_vpc" {
  provider                = google.kafka
  name                    = local.var.kafka_network_name
  auto_create_subnetworks = false
}

resource "google_compute_network" "integrations_vpc" {
  provider                = google.integrations
  name                    = local.var.integrations_network_name
  auto_create_subnetworks = false
}

resource "google_compute_network" "observability_vpc" {
  provider                = google.observability
  name                    = local.var.observability_network_name
  auto_create_subnetworks = false
}

# =================== Subnets ===================
resource "google_compute_subnetwork" "kafka_subnet" {
  provider                 = google.kafka
  name                     = local.var.kafka_subnet_name
  region                   = local.var.region
  network                  = google_compute_network.kafka_vpc.id
  ip_cidr_range            = local.var.kafka_subnet_cidr
  private_ip_google_access = true
}

resource "google_compute_subnetwork" "integrations_subnet" {
  provider                 = google.integrations
  name                     = local.var.integrations_subnet_name
  region                   = local.var.region
  network                  = google_compute_network.integrations_vpc.id
  ip_cidr_range            = local.var.integrations_subnet_cidr
  private_ip_google_access = true
}

resource "google_compute_subnetwork" "observability_subnet" {
  provider                 = google.observability
  name                     = local.var.observability_subnet_name
  region                   = local.var.region
  network                  = google_compute_network.observability_vpc.id
  ip_cidr_range            = local.var.observability_subnet_cidr
  private_ip_google_access = true
}

# =================== Firewalls (somente ICMP e SSH) ===================
# ICMP (ping) liberado apenas entre as 3 subnets (via peering)
resource "google_compute_firewall" "kafka_allow_icmp" {
  provider      = google.kafka
  name          = "allow-icmp-peering"
  network       = google_compute_network.kafka_vpc.name
  direction     = "INGRESS"
  source_ranges = local.all_cidrs

  allow {
    protocol = "icmp"
  }
}

resource "google_compute_firewall" "integrations_allow_icmp" {
  provider      = google.integrations
  name          = "allow-icmp-peering"
  network       = google_compute_network.integrations_vpc.name
  direction     = "INGRESS"
  source_ranges = local.all_cidrs

  allow {
    protocol = "icmp"
  }
}

resource "google_compute_firewall" "observability_allow_icmp" {
  provider      = google.observability
  name          = "allow-icmp-peering"
  network       = google_compute_network.observability_vpc.name
  direction     = "INGRESS"
  source_ranges = local.all_cidrs

  allow {
    protocol = "icmp"
  }
}

# SSH entre as 3 subnets (bastion -> demais VMs, e acesso cruzado entre projetos)
resource "google_compute_firewall" "kafka_allow_ssh_peering" {
  provider      = google.kafka
  name          = "allow-ssh-peering"
  network       = google_compute_network.kafka_vpc.name
  direction     = "INGRESS"
  source_ranges = local.all_cidrs

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

resource "google_compute_firewall" "integrations_allow_ssh_peering" {
  provider      = google.integrations
  name          = "allow-ssh-peering"
  network       = google_compute_network.integrations_vpc.name
  direction     = "INGRESS"
  source_ranges = local.all_cidrs

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

resource "google_compute_firewall" "observability_allow_ssh_peering" {
  provider      = google.observability
  name          = "allow-ssh-peering"
  network       = google_compute_network.observability_vpc.name
  direction     = "INGRESS"
  source_ranges = local.all_cidrs

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

# SSH via IAP (opcional, mas recomendado)
resource "google_compute_firewall" "kafka_allow_ssh_iap" {
  provider      = google.kafka
  name          = "allow-ssh-iap"
  network       = google_compute_network.kafka_vpc.name
  direction     = "INGRESS"
  source_ranges = local.var.ssh_iap_source_ranges

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

resource "google_compute_firewall" "integrations_allow_ssh_iap" {
  provider      = google.integrations
  name          = "allow-ssh-iap"
  network       = google_compute_network.integrations_vpc.name
  direction     = "INGRESS"
  source_ranges = local.var.ssh_iap_source_ranges

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

resource "google_compute_firewall" "observability_allow_ssh_iap" {
  provider      = google.observability
  name          = "allow-ssh-iap"
  network       = google_compute_network.observability_vpc.name
  direction     = "INGRESS"
  source_ranges = local.var.ssh_iap_source_ranges

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

# =================== Firewalls EXTERNOS (0.0.0.0/0) ===================

# Prometheus (9090) — Observability, tag metrics
resource "google_compute_firewall" "observability_allow_external_prometheus" {
  provider  = google.observability
  count     = local.expose_dashboards ? 1 : 0
  name      = "allow-external-prometheus"
  network   = google_compute_network.observability_vpc.name
  direction = "INGRESS"

  source_ranges = local.external_source_ranges
  target_tags   = ["metrics"]

  allow {
    protocol = "tcp"
    ports    = [local.var.external_ports.prometheus]
  }
}

# Grafana (3000) — Observability, tag metrics
resource "google_compute_firewall" "observability_allow_external_grafana" {
  provider  = google.observability
  count     = local.expose_dashboards ? 1 : 0
  name      = "allow-external-grafana"
  network   = google_compute_network.observability_vpc.name
  direction = "INGRESS"

  source_ranges = local.external_source_ranges
  target_tags   = ["metrics"]

  allow {
    protocol = "tcp"
    ports    = [local.var.external_ports.grafana]
  }
}

# Kibana (5601) — Observability, tag logs
resource "google_compute_firewall" "observability_allow_external_kibana" {
  provider  = google.observability
  count     = local.expose_dashboards ? 1 : 0
  name      = "allow-external-kibana"
  network   = google_compute_network.observability_vpc.name
  direction = "INGRESS"

  source_ranges = local.external_source_ranges
  target_tags   = ["logs"]

  allow {
    protocol = "tcp"
    ports    = [local.var.external_ports.kibana]
  }
}

# Jenkins (8080) — Kafka project, tag ci
resource "google_compute_firewall" "kafka_allow_external_jenkins" {
  provider  = google.kafka
  count     = local.expose_dashboards ? 1 : 0
  name      = "allow-external-jenkins"
  network   = google_compute_network.kafka_vpc.name
  direction = "INGRESS"

  source_ranges = local.external_source_ranges
  target_tags   = ["ci"]

  allow {
    protocol = "tcp"
    ports    = [local.var.external_ports.jenkins]
  }
}

# AKHQ (8081) — Integrations project, tag kafka-ui
resource "google_compute_firewall" "integrations_allow_external_akhq" {
  provider  = google.integrations
  count     = local.expose_dashboards ? 1 : 0
  name      = "allow-external-akhq"
  network   = google_compute_network.integrations_vpc.name
  direction = "INGRESS"

  source_ranges = local.external_source_ranges
  target_tags   = ["kafka-ui"]

  allow {
    protocol = "tcp"
    ports    = [local.var.external_ports.akhq]
  }
}

# =================== Firewalls INTERNOS (entre subnets via peering) ===================

# Kafka 9092/9093 — destino brokers tag kafka (origem 10.1 e 10.2)
resource "google_compute_firewall" "kafka_allow_internal_kafka_clients" {
  provider  = google.kafka
  name      = "allow-internal-kafka-9092-9093"
  network   = google_compute_network.kafka_vpc.name
  direction = "INGRESS"

  source_ranges = [local.kafka_cidr, local.integrations_cidr]
  target_tags   = ["kafka"]

  allow {
    protocol = "tcp"
    ports    = [
      local.var.internal_ports.kafka_plaintext,
      local.var.internal_ports.kafka_tls
    ]
  }
}

# KRaft controller 9094 — somente dentro do kafka-network
resource "google_compute_firewall" "kafka_allow_internal_kraft_controller" {
  provider  = google.kafka
  name      = "allow-internal-kraft-9094"
  network   = google_compute_network.kafka_vpc.name
  direction = "INGRESS"

  source_ranges = [local.kafka_cidr]
  target_tags   = ["kafka"]

  allow {
    protocol = "tcp"
    ports    = [local.var.internal_ports.kraft_controller]
  }
}

# ZooKeeper 2181/2888/3888 — somente dentro do kafka-network
resource "google_compute_firewall" "kafka_allow_internal_zookeeper" {
  provider  = google.kafka
  name      = "allow-internal-zookeeper"
  network   = google_compute_network.kafka_vpc.name
  direction = "INGRESS"

  source_ranges = [local.kafka_cidr]
  target_tags   = ["kafka"]

  allow {
    protocol = "tcp"
    ports    = [
      local.var.internal_ports.zookeeper_client,
      local.var.internal_ports.zookeeper_peer,
      local.var.internal_ports.zookeeper_elect
    ]
  }
}

# Databases 3306/5432/27017 — Integrations, destino tag databases (origem 10.1 e 10.2)
resource "google_compute_firewall" "integrations_allow_internal_databases" {
  provider  = google.integrations
  name      = "allow-internal-databases"
  network   = google_compute_network.integrations_vpc.name
  direction = "INGRESS"

  source_ranges = [local.kafka_cidr, local.integrations_cidr]
  target_tags   = ["databases"]

  allow {
    protocol = "tcp"
    ports    = [
      local.var.internal_ports.mysql,
      local.var.internal_ports.postgres,
      local.var.internal_ports.mongodb
    ]
  }
}

# Platform 8083/8088 — Integrations, destino tag platform (origem 10.1 e 10.2)
resource "google_compute_firewall" "integrations_allow_internal_platform" {
  provider  = google.integrations
  name      = "allow-internal-platform-8083-8088"
  network   = google_compute_network.integrations_vpc.name
  direction = "INGRESS"

  source_ranges = [local.kafka_cidr, local.integrations_cidr]
  target_tags   = ["platform"]

  allow {
    protocol = "tcp"
    ports    = [
      local.var.internal_ports.connect,
      local.var.internal_ports.ksqldb
    ]
  }
}

# Exporters 9100/9404 — permitir somente do metric-server (10.3.0.11/32)

resource "google_compute_firewall" "kafka_allow_internal_exporters" {
  provider  = google.kafka
  name      = "allow-internal-exporters"
  network   = google_compute_network.kafka_vpc.name
  direction = "INGRESS"

  source_ranges = ["${local.metric_server_ip}/32"]

  allow {
    protocol = "tcp"
    ports    = [
      local.var.internal_ports.node_exporter,
      local.var.internal_ports.jmx_exporter
    ]
  }
}

resource "google_compute_firewall" "integrations_allow_internal_exporters" {
  provider  = google.integrations
  name      = "allow-internal-exporters"
  network   = google_compute_network.integrations_vpc.name
  direction = "INGRESS"

  source_ranges = ["${local.metric_server_ip}/32"]

  allow {
    protocol = "tcp"
    ports    = [
      local.var.internal_ports.node_exporter,
      local.var.internal_ports.jmx_exporter
    ]
  }
}

resource "google_compute_firewall" "observability_allow_internal_exporters" {
  provider  = google.observability
  name      = "allow-internal-exporters"
  network   = google_compute_network.observability_vpc.name
  direction = "INGRESS"

  source_ranges = ["${local.metric_server_ip}/32"]

  allow {
    protocol = "tcp"
    ports    = [
      local.var.internal_ports.node_exporter,
      local.var.internal_ports.jmx_exporter
    ]
  }
}

# Elasticsearch interno 9200/9300 — Observability, destino tag logs (origem 10.3 e 10.2)
resource "google_compute_firewall" "observability_allow_internal_elasticsearch" {
  provider  = google.observability
  name      = "allow-internal-elasticsearch"
  network   = google_compute_network.observability_vpc.name
  direction = "INGRESS"

  source_ranges = [local.observability_cidr, local.integrations_cidr]
  target_tags   = ["logs"]

  allow {
    protocol = "tcp"
    ports    = [
      local.var.internal_ports.elastic_http,
      local.var.internal_ports.elastic_trans
    ]
  }
}

# Jenkins agents (50000) — opcional, Kafka project, destino tag ci
resource "google_compute_firewall" "kafka_allow_internal_jenkins_agents" {
  provider  = google.kafka
  count     = try(local.var.enable_jenkins_agents, false) ? 1 : 0
  name      = "allow-internal-jenkins-agents"
  network   = google_compute_network.kafka_vpc.name
  direction = "INGRESS"

  source_ranges = [local.kafka_cidr, local.integrations_cidr]
  target_tags   = ["ci"]

  allow {
    protocol = "tcp"
    ports    = [local.var.internal_ports.jenkins_agents]
  }
}

# =================== VPC Peering (full mesh) ===================
# Serializado para evitar "peering operation in progress".

# --- Kafka <-> Integrations ---
resource "google_compute_network_peering" "kafka_to_integrations" {
  provider             = google.kafka
  name                 = "peer-kafka-to-integrations"
  network              = google_compute_network.kafka_vpc.self_link
  peer_network         = google_compute_network.integrations_vpc.self_link
  export_custom_routes = true
  import_custom_routes = true
}

resource "time_sleep" "wait_kafka_to_integrations" {
  depends_on      = [google_compute_network_peering.kafka_to_integrations]
  create_duration = "15s"
}

resource "google_compute_network_peering" "integrations_to_kafka" {
  provider             = google.integrations
  name                 = "peer-integrations-to-kafka"
  network              = google_compute_network.integrations_vpc.self_link
  peer_network         = google_compute_network.kafka_vpc.self_link
  depends_on           = [time_sleep.wait_kafka_to_integrations]
  export_custom_routes = true
  import_custom_routes = true
}

resource "time_sleep" "wait_integrations_to_kafka" {
  depends_on      = [google_compute_network_peering.integrations_to_kafka]
  create_duration = "15s"
}

# --- Kafka <-> Observability ---
resource "google_compute_network_peering" "kafka_to_observability" {
  provider             = google.kafka
  name                 = "peer-kafka-to-observability"
  network              = google_compute_network.kafka_vpc.self_link
  peer_network         = google_compute_network.observability_vpc.self_link
  depends_on           = [time_sleep.wait_integrations_to_kafka]
  export_custom_routes = true
  import_custom_routes = true
}

resource "time_sleep" "wait_kafka_to_observability" {
  depends_on      = [google_compute_network_peering.kafka_to_observability]
  create_duration = "15s"
}

resource "google_compute_network_peering" "observability_to_kafka" {
  provider             = google.observability
  name                 = "peer-observability-to-kafka"
  network              = google_compute_network.observability_vpc.self_link
  peer_network         = google_compute_network.kafka_vpc.self_link
  depends_on           = [time_sleep.wait_kafka_to_observability]
  export_custom_routes = true
  import_custom_routes = true
}

resource "time_sleep" "wait_observability_to_kafka" {
  depends_on      = [google_compute_network_peering.observability_to_kafka]
  create_duration = "15s"
}

# --- Integrations <-> Observability ---
resource "google_compute_network_peering" "integrations_to_observability" {
  provider             = google.integrations
  name                 = "peer-integrations-to-observability"
  network              = google_compute_network.integrations_vpc.self_link
  peer_network         = google_compute_network.observability_vpc.self_link
  depends_on           = [time_sleep.wait_observability_to_kafka]
  export_custom_routes = true
  import_custom_routes = true
}

resource "time_sleep" "wait_integrations_to_observability" {
  depends_on      = [google_compute_network_peering.integrations_to_observability]
  create_duration = "15s"
}

resource "google_compute_network_peering" "observability_to_integrations" {
  provider             = google.observability
  name                 = "peer-observability-to-integrations"
  network              = google_compute_network.observability_vpc.self_link
  peer_network         = google_compute_network.integrations_vpc.self_link
  depends_on           = [time_sleep.wait_integrations_to_observability]
  export_custom_routes = true
  import_custom_routes = true
}

# =================== Outputs ===================
output "networks" {
  value = {
    kafka         = google_compute_network.kafka_vpc.name
    integrations  = google_compute_network.integrations_vpc.name
    observability = google_compute_network.observability_vpc.name
  }
}

output "subnets" {
  value = {
    kafka         = google_compute_subnetwork.kafka_subnet.ip_cidr_range
    integrations  = google_compute_subnetwork.integrations_subnet.ip_cidr_range
    observability = google_compute_subnetwork.observability_subnet.ip_cidr_range
  }
}
