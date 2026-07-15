variable "project_id" {
  description = "The Google Cloud project ID."
  type        = string
  default     = "quest-ph"
}

variable "region" {
  description = "The Google Cloud region for resources."
  type        = string
  default     = "asia-southeast1" # Default from plan.md
}