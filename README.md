# Scoutflo Cloud Bill Hackathon: participant handover

> Quick start: see [Scoutflo-Cloud-Bill-Hackathon-Participant-Guide.pdf](Scoutflo-Cloud-Bill-Hackathon-Participant-Guide.pdf).

## The problem

A small team runs a handful of services on AWS. Their bill keeps growing and nobody has looked at it in a year. You have **read-only access** to their environment. Find where the money is wasted, say how much each fix saves, how risky it is, and write the fix in Terraform.

Not everything that looks idle should be touched. A good answer says what you would change, what you would leave alone, and what you could not know.

## Access

- **Account:** 676897631997, **region: ap-south-2 (Hyderabad) only**. Every other region is blocked.
- Credentials are shared separately (never commit them). Add them to `~/.aws/credentials`:

  ```ini
  [hackathon]
  aws_access_key_id = <from organisers>
  aws_secret_access_key = <from organisers>
  region = ap-south-2
  ```

- Check it works:

  ```bash
  aws sts get-caller-identity --profile hackathon
  aws ec2 describe-instances --profile hackathon --region ap-south-2
  ```

**You can:** describe and list resources, read their configuration and tags, read CloudWatch metrics, and use the AWS Price List API (`aws pricing get-products --region us-east-1`).

**You cannot:** read S3 object contents or log events, use Cost Explorer or billing, use IAM, see other regions, or change anything.

## What you get

| Path | What it is |
|---|---|
| `infra/` | The Terraform that built the environment. Your fixes go here. |
| `data/usage.json`, `data/usage.csv` | 30 days of utilisation per resource ID (CPU, memory, disk, network, storage, schedule) |
| `data/mock-bill.csv` | Last month's bill per resource at on-demand ap-south-2 prices |
| `scoring/submission-template.json` | The format for your answer |

> **CloudWatch metrics in this account are not real usage.** The servers are idle test machines. Use `data/usage.json` for utilisation. Memory is only in the usage file.

## Tips (read before you start)

- **Dates and sizes reported by AWS are not real history either.** The environment was built on 2026-12-12, so launch and creation dates show today, and the log group and bucket look empty. `data/usage.json` is the history: trust it over what AWS reports.
- **Inventory everything at once:** `aws resourcegroupstaggingapi get-resources --profile hackathon --region ap-south-2`
- **Snapshots:** always add `--owner-ids self`, or you get thousands of public AWS snapshots:
  `aws ec2 describe-snapshots --owner-ids self --profile hackathon --region ap-south-2`
- **Volumes:** `describe-volumes` also shows each server's root disk. Those are in the bill too.
- **Pricing API needs `--region us-east-1`** (it doesn't exist in ap-south-2). Filter by `regionCode`:
  ```bash
  aws pricing get-products --profile hackathon --region us-east-1 --service-code AmazonEC2 --filters \
    Type=TERM_MATCH,Field=regionCode,Value=ap-south-2 Type=TERM_MATCH,Field=instanceType,Value=t3.large \
    Type=TERM_MATCH,Field=operatingSystem,Value=Linux Type=TERM_MATCH,Field=tenancy,Value=Shared \
    Type=TERM_MATCH,Field=preInstalledSw,Value=NA Type=TERM_MATCH,Field=capacitystatus,Value=Used
  ```
  Usage types in this region start with `APS5-` (e.g. `APS5-EBS:VolumeUsage.gp3`). Public IPv4 is under service `AmazonVPC`.
- **Watch the units:** gp3 throughput is priced per **GiBps**-month; divide by 1024 for per-MB/s.
- **Blocked on purpose:** Compute Optimizer, Cost Explorer, Cost Optimization Hub, listing objects or versions in S3. Do the analysis yourself from `data/`.
- **`terraform plan` will fail for you** (no state, no write access). That's expected: `terraform init`, `fmt` and `validate` work.

## What to deliver

1. **`submission.json`** in the template's format, one entry per resource you assessed:
   - `resource_id`: the real AWS ID (or bucket / log group name)
   - `action`: one of `delete`, `snapshot_and_delete`, `downsize`, `modify_volume`, `release`, `lifecycle_rule`, `set_retention`, `schedule`, `stop`, `keep`, `needs_decision`, `other`
   - `target`: new size or setting, where it applies (e.g. `t3.medium`, `30 days`)
   - `saving_usd_month` and `calculation`: show your maths with the unit prices
   - `risk`: `Low`, `Medium` or `High`
   - `rollback`: how you would undo it
   - `could_not_know`: what the data did not tell you
   - `terraform_pr`: link to your change
2. **A Terraform change** to `infra/` for each fix. Change only the resource you mean to. Run `terraform fmt` and `terraform validate`. You do not have the state file; organisers run `terraform plan` on your change.

## How to submit

1. Fork this repo (or clone it and push a branch if you have access).
2. Make your Terraform changes in `infra/` and add your answer as `submissions/<team-name>.json`.
3. Open **one pull request** to `master` titled `Team <team-name>`. Put the PR link in `terraform_pr` for each finding.

## How you are scored

| Part | Weight |
|---|---|
| Findings: real problems found, minus false positives | 30% |
| Dollar accuracy: within ±10% full credit, ±25% half credit | 25% |
| Risk rating: correct rating; calling a dangerous change safe is a heavy penalty | 30% |
| Terraform: touches only the intended resource, fmt/validate pass, plan shows the expected change | 15% |

Use 730 hours per month. Prices are on-demand, ap-south-2, USD, before tax.

## Rules

- Do not share or commit the credentials.
- Do not try to get around the access limits. If something you need is blocked, ask an organiser.
- Coding agents and AI tools are allowed. You are responsible for what they submit.
