# Prometheus in the homelab, reached through Grafana Private Datasource Connect (agent on the Prometheus VM).
locals {
  homelab_prometheus_uid = "eed6cm97gr280b" # datasource `us-homelab1`
}

resource "grafana_folder" "homelab" {
  uid   = "homelab"
  title = "Homelab"
}

resource "grafana_rule_group" "fluent_bit" {
  name             = "fluent-bit"
  folder_uid       = grafana_folder.homelab.uid
  interval_seconds = 60

  # fluent-bit counts every record it gives up on (retries exhausted, unrecoverable 4xx such as
  # drop_unrecoverable_records, no-retry errors) in fluentbit_output_dropped_records_total, so any
  # increase means logs that never reached Elasticsearch. One alert per instance.
  rule {
    name      = "FluentBitDroppedRecords"
    condition = "B"

    # The provider's default for a failed query is Alerting, which turned a Prometheus VM roll (the PDC agent
    # runs there) into a "dropped records" alert per series. Error = one DatasourceError alert instead, and
    # `for` = it must last 5m first, so a 1-2 minute roll stays quiet. Real drops still notify: the 15m
    # increase() stays above 0 well past 5m.
    exec_err_state = "Error"
    for            = "5m"

    data {
      ref_id         = "A"
      datasource_uid = local.homelab_prometheus_uid
      relative_time_range {
        from = 900
        to   = 0
      }
      model = jsonencode({
        refId   = "A"
        expr    = "increase(fluentbit_output_dropped_records_total[15m])"
        instant = true
        range   = false
      })
    }

    data {
      ref_id         = "B"
      datasource_uid = "__expr__"
      relative_time_range {
        from = 0
        to   = 0
      }
      model = jsonencode({
        refId      = "B"
        type       = "threshold"
        expression = "A"
        conditions = [{
          evaluator = {
            type   = "gt"
            params = [0]
          }
        }]
      })
    }

    # When the query fails, Grafana puts -1 in $values (or leaves A out), so say that instead of a count.
    # __dashboardUid__/__panelId__ link the rule to the dashboard's "Dropped records" panel (panel-6), so the
    # alert links to it. (Screenshots of that panel in notifications need a Cloud support request, which the
    # free plan can't open.)
    annotations = {
      __dashboardUid__ = grafana_apps_dashboard_dashboard_v2.fluent_bit.metadata.uid
      __panelId__      = "6"
      summary          = "fluent-bit on {{ $labels.instance }} dropped records"
      description      = "{{ with $values.A }}{{ if ge .Value 0.0 }}fluent-bit output {{ $labels.name }} on {{ $labels.instance }} dropped {{ printf \"%.0f\" .Value }} records in the last 15m: logs that never reached Elasticsearch. Check `journalctl -u fluent-bit` there.{{ else }}The query failed (Prometheus or its PDC agent unreachable?), so nothing was measured.{{ end }}{{ else }}The query failed (Prometheus or its PDC agent unreachable?), so nothing was measured.{{ end }}"
    }
  }
}
