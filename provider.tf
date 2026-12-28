# The service account token comes from GRAFANA_AUTH (a Viewer token in PR plans, an Editor token only
# in the `apply` environment).
provider "grafana" {
  url = "https://rmb938.grafana.net/"
}
