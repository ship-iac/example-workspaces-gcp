# example-workspaces-gcp

[shipmate](https://github.com/ship-iac/shipmate) on Google Cloud with the workspace layout: each component is written once and runs in one OpenTofu workspace per environment. [OpenTofu](https://opentofu.org/) builds it, [Terramate](https://terramate.io/) orders it, and shipmate plans and applies it from pull requests.

| Component | Applies after | Creates in `dev` and in `prod` |
| --- | --- | --- |
| [`network`](network) | | one storage object that stands for a network |
| [`app`](app) | `network` | one storage object that stands for an application |

```
.github/shipmate-config.yml   environments, service accounts, order
root.tm.hcl                   generates backend.tf and provider.tf in each component
network/  app/                main.tf, variables.tf and outputs.tf, written by hand
policy/                       naming rules that lint checks
```

## When to choose workspaces

Choose them when your repository already uses them. For a new one, the [tfvars layout](https://github.com/ship-iac/example-tfvars-gcp) keeps the state of each environment in its own bucket and needs no more files.

## One state bucket for every environment

| | `dev` | `prod` |
| --- | --- | --- |
| State bucket | `shipmate-example-shared-state-…` | the same bucket |
| State of `network` | `workspaces/network/dev.tfstate` | `workspaces/network/prod.tfstate` |
| Resource bucket | `shipmate-example-dev-…` | `shipmate-example-prod-…` |
| Service accounts | `shipmate-dev-plan`, `shipmate-dev-apply` | `shipmate-prod-plan`, `shipmate-prod-apply` |

- shipmate sets `TF_WORKSPACE` to the name of the environment. The code reads it as `terraform.workspace`.
- With the grants used here, every service account reaches all of the state bucket. The `dev` plan account can read `prod` state, and the `dev` apply account can overwrite it. Neither can change a `prod` resource.
- Values that differ per environment, such as `cidr`, are in `main.tf`. A plan in another workspace, `default` included, fails because the value is missing.

The setup of the buckets, accounts and logins is described in shipmate's [`docs/gcp.md`](https://github.com/ship-iac/shipmate/blob/main/docs/gcp.md).

## GitHub variables

[`.github/shipmate-config.yml`](.github/shipmate-config.yml) reads every id from a repository variable and passes the first two to the components. When one is missing, every run stops.

| Variable | Value |
| --- | --- |
| `GCP_PROJECT_ID` | the project's id |
| `GCP_PROJECT_NUMBER` | the project's number, which also ends the name of every bucket |
| `GCP_PROVIDER` | `projects/<number>/locations/global/workloadIdentityPools/<pool>/providers/<provider>` |
| `GCP_DEV_PLAN`, `GCP_DEV_APPLY`, `GCP_PROD_PLAN`, `GCP_PROD_APPLY` | the address of that service account |

- A change to a variable takes effect on the next run, without a pull request.
- Do not change the first two on their own. The number names the state buckets: with another one, every component starts from an empty state and plans to create what already exists. Move the state first, and then plan each open pull request again.
- The ids are not secret: Actions logs and plan comments can show them.

## Do not copy

- **`@main` in the workflows.** This sample runs shipmate's newest code to test it on Google Cloud. Pin the full commit SHA of a release, as [`docs/getting-started.md`](https://github.com/ship-iac/shipmate/blob/main/docs/getting-started.md) shows.
- **No required review.** One person maintains this sample. Require an approval in the branch rules: `shipmate apply` then refuses until the pull request has one.
- **Shared accounts.** Two other samples use the same service accounts and resource buckets. Give each repository its own.

## Change a component

1. Edit `main.tf`, `variables.tf` or `outputs.tf`. For `backend.tf` and `provider.tf`, edit `root.tm.hcl` and run `terramate generate`.
2. Open a pull request. shipmate comments the plan of each environment.
3. When the plans look right and `lint` is green, comment `shipmate apply`. `dev` finishes before `prod` starts.
4. Merge when `shipmate / gate` is green too.

A new component declares `project_id` and `project_number`, and needs its entries in [`policy/resources.rego`](policy/resources.rego).

## Add an environment

[#2](https://github.com/ship-iac/example-workspaces-gcp/pull/2) added `prod`.

1. Create its resource bucket, service accounts and GitHub Environments. Give the accounts access to that bucket and to the state bucket, and bind the login of each GitHub Environment to its account. A login's subject differs from that of `dev` only in the environment's name. Set the variables of its service accounts.
2. Merge its entries under `identities` and `environments` in `.github/shipmate-config.yml` on their own, because shipmate reads that file from the default branch. Give the environment the same `TF_VAR_project_id` and `TF_VAR_project_number` as `dev`.
3. In one pull request, add its `env/` tag and values to each component, its name to the plan loop of [`.github/workflows/lint.yml`](.github/workflows/lint.yml), and its entries to `policy/resources.rego`.

shipmate creates the workspaces when it plans that pull request.

## Lint

The `lint` check runs on every pull request and needs no cloud login:

| Tool | Refuses |
| --- | --- |
| `tofu fmt` | unformatted files |
| [tflint](https://github.com/terraform-linters/tflint) | a missing `main.tf`, `variables.tf` or `outputs.tf`, a variable or output declared in another file, and a name that is not snake case |
| [OPA](https://www.openpolicyagent.org/), file names | a `.tf` or `.tofu` file, or its `.json` form, not named `main.tf`, `variables.tf`, `outputs.tf`, `backend.tf` or `provider.tf` |
| OPA, planned resources | a plan of any component and environment that differs from the list in `policy/resources.rego` in type, bucket or name |

[`.github/workflows/lint.yml`](.github/workflows/lint.yml) holds the commands, and [`policy/`](policy) the OPA rules with their tests.

## License

Apache License 2.0. See [LICENSE](LICENSE).
