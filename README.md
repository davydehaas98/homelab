# Homelab

**Pipelines:**

[![Validate](https://github.com/davydehaas98/homelab/actions/workflows/validate.yaml/badge.svg?event=pull_request)](https://github.com/davydehaas98/homelab/actions/workflows/validate.yaml)<br/>
[![Terraform Cloudflare](https://github.com/davydehaas98/homelab/actions/workflows/terraform-cloudflare.yaml/badge.svg)](https://github.com/davydehaas98/homelab/actions/workflows/terraform-cloudflare.yaml)<br/>
[![Terraform AWS](https://github.com/davydehaas98/homelab/actions/workflows/terraform-aws.yaml/badge.svg)](https://github.com/davydehaas98/homelab/actions/workflows/terraform-aws.yaml)<br/>
[![Terraform OCI](https://github.com/davydehaas98/homelab/actions/workflows/terraform-oci.yaml/badge.svg)](https://github.com/davydehaas98/homelab/actions/workflows/terraform-oci.yaml)

**Versions:**

[![Talos](https://img.shields.io/badge/dynamic/yaml?url=https%3A%2F%2Fraw.githubusercontent.com%2Fdavydehaas98%2Fhomelab%2Fmain%2Fkubernetes%2Fcore%2Ftuppr%2Fvalues.yaml&query=%24.talos.image.tag&label=Talos&logo=talos)](kubernetes/core/tuppr/values.yaml)<br/>
[![Kubernetes](https://img.shields.io/badge/dynamic/yaml?url=https%3A%2F%2Fraw.githubusercontent.com%2Fdavydehaas98%2Fhomelab%2Fmain%2Fkubernetes%2Fcore%2Ftuppr%2Fvalues.yaml&query=%24.kubernetes.image.tag&label=Kubernetes&logo=kubernetes)](kubernetes/core/tuppr/values.yaml)<br/>
[![Cilium](https://img.shields.io/badge/dynamic/yaml?url=https%3A%2F%2Fraw.githubusercontent.com%2Fdavydehaas98%2Fhomelab%2Fmain%2Fkubernetes%2Fcore%2Fcilium%2FChart.yaml&query=%24.dependencies%5B0%5D.version&label=Cilium&logo=cilium)](kubernetes/core/cilium/Chart.yaml)<br/>
[![Argo CD](https://img.shields.io/badge/dynamic/toml?url=https%3A%2F%2Fraw.githubusercontent.com%2Fdavydehaas98%2Fhomelab%2Fmain%2Fmise.toml&query=%24.tools.argocd&label=Argo%20CD&logo=argo)](kubernetes/core/argocd/Chart.yaml)<br/>
[![Terraform](https://img.shields.io/badge/dynamic/toml?url=https%3A%2F%2Fraw.githubusercontent.com%2Fdavydehaas98%2Fhomelab%2Fmain%2Fmise.toml&query=%24.tools.terraform&label=Terraform&logo=terraform)](docs/terraform/index.md)

[![License](https://img.shields.io/github/license/davydehaas98/homelab)](LICENSE)

Kubernetes cluster `yggdrasil` on Talos, with Cilium and Argo CD. Argo CD deploys `kubernetes/` from `main`.
The documentation is at <https://davydehaas98.github.io/homelab/>, built from [`docs/`](docs/index.md). Agent guidance is in
[`AGENTS.md`](AGENTS.md).
