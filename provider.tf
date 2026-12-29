# The service account token comes from GRAFANA_AUTH (a Viewer token in PR plans, an Editor token only
# in the `apply` environment).
provider "grafana" {
  url = "https://rmb938.grafana.net/"
  # The App Platform resources (grafana_apps_*) call the Kubernetes-style API, whose namespace on Grafana
  # Cloud is `stacks-<stack_id>`; without this they use `default` and get 403 "invalid namespace".
  stack_id = 545394
}
