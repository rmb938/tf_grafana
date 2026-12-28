# The whole notification policy tree. Contact point `pagerduty` (PagerDuty Events v2) is made by hand in
# the Grafana UI, so its integration key stays out of Terraform; it must exist before this applies.
# group_by is Grafana's default root grouping. The default email contact point stays, unused.
resource "grafana_notification_policy" "root" {
  contact_point = "pagerduty"
  group_by      = ["grafana_folder", "alertname"]
}
