variable "cluster_name" {
  type        = string
  description = "EKS cluster name (e.g. routebox-dev)."
}

variable "kubernetes_version" {
  type        = string
  description = "Kubernetes version to use for the EKS cluster."
  default     = "1.35"
}

variable "subnet_ids" {
  type        = list(string)
  description = "Subnet IDs where the cluster control plane and nodes are placed."
}

variable "node_instance_types" {
  type        = list(string)
  description = "EC2 instance types for the managed node group."
  default     = ["t3.medium"]
}

variable "node_disk_size" {
  type        = number
  description = "Root volume size in GiB for each node."
  default     = 20
}

variable "node_min_size" {
  type        = number
  description = "Minimum number of nodes in the node group."
}

variable "node_max_size" {
  type        = number
  description = "Maximum number of nodes in the node group."
}

variable "node_desired_size" {
  type        = number
  description = "Desired number of nodes in the node group."
}

variable "admin_role_arn" {
  type        = string
  description = "IAM role ARN granted cluster-admin via EKS access entry (typically an SSO role)."
}

variable "cluster_log_types" {
  type        = list(string)
  description = "EKS control plane log types to enable."
  default     = ["api", "audit", "authenticator"]
}
