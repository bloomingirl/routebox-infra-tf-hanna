# Contributing

This repository is a solo, portfolio-driven project, but it follows a standard workflow to reflect real-world platform engineering practices.

## Workflow
1. Create a feature branch: `git checkout -b feature/short-description`
2. Make changes and validate: `terraform validate && terraform fmt`
3. Test the change in the `dev` environment with `terraform plan`
4. Open a pull request describing the change and include the plan output
5. Merge after review

## Code Standards
- Use consistent, descriptive resource naming
- Document all variables with `description` and `type`
- Use locals for computed values and resource naming
- Keep modules focused on a single responsibility
- Tag all resources with environment and project context

## Reporting Issues
Open a GitHub Issue describing the problem, the expected behavior, and steps to reproduce, including Terraform version, provider version, and environment.
