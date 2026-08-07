# Troubleshooting

Common issues encountered while working with this repository, and how to resolve them.

## Error acquiring the state lock
Another process may be holding the lock, or a previous run was interrupted.

`terraform force-unlock <LOCK_ID>`

Use this with caution, and only after confirming no other apply is in progress.

## No valid credential sources found
Your AWS CLI credentials are not configured or have expired.

`aws configure`
`aws sts get-caller-identity`

## Module not found
Cached modules may be stale or missing.

`terraform init -upgrade`

## Unexpected plan diffs
If `terraform plan` shows unexpected changes, check for manual changes made outside Terraform, such as console edits, and reconcile with `terraform import` or by adjusting the configuration to match reality.

## Further Help
Open a GitHub Issue with the Terraform version, provider version, and steps to reproduce.
