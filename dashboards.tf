# Dashboards are hand-written Kubernetes-style JSON (dashboard.grafana.app/v2, the stack's preferred
# version on Grafana 13) under dashboards/; the provider takes only `.spec`. The datasource uid is
# hard-coded to `us-homelab1`, like alert_rules.tf. Edit the file, not the dashboard: the UI is read-only
# for Terraform-managed dashboards.
resource "grafana_apps_dashboard_dashboard_v2" "fluent_bit" {
  metadata {
    uid        = "fluent-bit"
    folder_uid = grafana_folder.homelab.uid
  }

  spec {
    json = jsonencode(jsondecode(file("${path.module}/dashboards/fluent-bit.json")).spec)
  }
}
