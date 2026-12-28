terraform {
  required_providers {
    grafana = {
      source  = "grafana/grafana"
      version = "5.3.0"
    }
  }

  backend "gcs" {
    bucket = "rmb-lab-tf_grafana"
  }
}
