# Terraform Infrastructure Platform

A small, self-service infrastructure platform on AWS. Reusable Terraform modules build three isolated environments (dev, staging, production). A GitHub Actions pipeline reviews, deploys and monitors them without any stored AWS credentials.

Built as a hands-on DevOps learning project. Region: `ca-central-1`.

## What it does

- **Reusable modules** for the network (`vpc`), firewall (`security-group`) and server (`ec2-instance`), used unchanged by all three environments.
- **Three environments** with separate state and non-overlapping networks: dev `10.10.0.0/16`, staging `10.20.0.0/16`, production `10.30.0.0/16`.
- **Pull request checks:** format check, security scan (Trivy), `terraform validate`, and the plan for each environment posted as a PR comment.
- **Deployment on merge:** dev, then staging, then production, with a manual approval gate before production.
- **Drift detection:** a workflow runs `terraform plan -detailed-exitcode` on each environment and opens a GitHub issue when the live infrastructure differs from the code.
- **No stored secrets:** GitHub authenticates to AWS with OIDC and receives short-lived credentials.

## Architecture

![Architecture diagram](docs/architecture.svg)

Each environment contains: one VPC, an internet gateway, one public subnet with a route table, one security group (HTTP in, all out), and one `t3.micro` server with an encrypted disk that serves a page showing its environment name.

## Repository layout

```
modules/
  vpc/              network, internet gateway, subnet, routes
  security-group/   firewall rules
  ec2-instance/     server and start-up page
environments/
  dev/ staging/ production/   each calls the three modules with its own name and CIDR
.github/workflows/
  pr-plan.yml       checks and plan comment on pull requests
  apply.yml         dev -> staging -> production (approval)
  drift.yml         drift detection (manual run; schedule ready)
docs/
  architecture.svg  architecture diagram shown above
  ai-prompt.md      reusable prompt and lessons for building a platform like this
```

## How it works

1. **Change:** edit Terraform on a branch and open a pull request.
2. **Review:** the pipeline checks the code and posts one plan per environment. A reviewer reads what would change.
3. **Deploy:** merging runs the apply workflow. Dev and staging deploy automatically. Production pauses until a required reviewer approves it in the GitHub Environment.
4. **Monitor:** the drift workflow compares reality with the code and reports differences as issues.

**State** lives in a versioned S3 bucket with public access blocked, one state file per environment, with S3 lock files so two runs cannot change the same state.

**Authentication** uses GitHub OIDC. The IAM role trusts only tokens from this repository, and the credentials expire after about an hour.

## Challenges and what I learned

- **OIDC login refused.** The role rejected the pipeline with "Not authorized to perform sts:AssumeRoleWithWebIdentity". The trust policy and provider were correct. I added a debug step that printed the token's real `sub` claim and found GitHub now includes numeric owner and repository IDs in it, so my pattern did not match. I updated the trust policy to accept the new format. Lesson: when authentication fails, print what is actually sent and compare it with what is expected.
- **Trivy action version.** The first runs failed because the action tag needed a `v` prefix, and then an older release depended on a missing version of another action. Using the latest release fixed it.
- **Drift workflow skipped its issue step.** The plan correctly found drift, but the step that reads the exit code did not fire. After disabling the `setup-terraform` wrapper and printing the exit code, the issue was created. The wrapper is the likely cause, since it was the only functional change.
- **A false drift from Windows line endings.** A server applied from a Windows laptop showed a changed `user_data` hash when planned on the Linux runner, probably from CRLF versus LF line endings in the start-up script. Applying only through the pipeline avoids it, and a `.gitattributes` rule could enforce LF.
- **Manual change detected.** I edited a VPC tag in the console on purpose, and the drift workflow reported it in an issue.

## Known gaps (deliberate, for cost and scope)

- Public subnet and public IP, with all outbound traffic allowed. Trivy reports both. A production design would use private subnets, a load balancer and restricted egress.
- The pipeline role uses `ec2:*`. It should be narrowed to the exact actions Terraform needs.
- The role trust allows any branch or pull request in this repository. It should be restricted, for example to `main` and the environments.
- One availability zone per environment, no NAT gateway, no logging or monitoring.
- Environments share one AWS account. Production setups use a separate account per environment.
- Apply runs a fresh plan rather than the exact plan that was reviewed.
- PR plan comments pile up on each push instead of updating one comment.
- Drift detection runs manually. The schedule is written but commented out, because the infrastructure is destroyed between sessions to avoid cost.

## Running it

Everything is destroyed after each session (`terraform destroy` in each environment folder), so nothing is running by default. To deploy, merge a change to `main` and approve production. Setup that is done once and kept: the S3 state bucket, the OIDC provider and the IAM role.

## Tools

Terraform, AWS (VPC, EC2, S3, IAM), GitHub Actions with OIDC, Trivy.