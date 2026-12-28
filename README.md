# tf_grafana
Terraform to manage the `rmb938` Grafana Cloud stack (https://rmb938.grafana.net/): alert rules and
notification policies.

## CI
* PR plans (`.github/workflows/pr.yaml`) use repo secret `GRAFANA_PLAN_TOKEN`: a token of service account
  `tf-grafana-plan` (role **Viewer**). They read state with `-lock=false`; GCS only lets them read.
* The main apply (`.github/workflows/main.yaml`) runs in GitHub environment `apply` (deployment branch
  `main` only, no required reviewer) and uses environment secret `GRAFANA_APPLY_TOKEN`: a token of service
  account `tf-grafana-apply` (role **Editor**). Only this environment can write the state bucket
  `rmb-lab-tf_grafana` (WIF provider `gha-tf-grafana`, set up in `rmb938/tf_gcp_rmb-lab`).
* Contact points that hold secrets (PagerDuty) are made by hand in the Grafana UI, so their keys are in no
  repo, CI secret or Terraform state. Terraform refers to them only by name: the root notification
  policy (`notification_policy.tf`) sends everything to contact point `pagerduty`.

## Running locally
```bash
export GRAFANA_AUTH=<a service account token>
terraform init
terraform plan -lock=false
```
