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

    annotations = {
      summary     = "fluent-bit on {{ $labels.instance }} dropped records"
      description = "fluent-bit output {{ $labels.name }} on {{ $labels.instance }} dropped {{ $values.A }} records in the last 15m: logs that never reached Elasticsearch. Check `journalctl -u fluent-bit` there."
    }
  }
}
