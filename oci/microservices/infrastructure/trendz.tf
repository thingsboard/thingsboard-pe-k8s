#
# Copyright © 2016-2026 The Thingsboard Authors
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

# Shared by Trendz and the python-executor: the executor rejects calls without it.
resource "random_password" "trendz_python_executor" {
  count = var.trendz_enabled ? 1 : 0

  length  = 64
  special = false
}

# Read by External Secrets Operator into trendz-secret.
resource "oci_vault_secret" "trendz" {
  count = var.trendz_enabled ? 1 : 0

  compartment_id = local.compartment_id
  vault_id       = oci_kms_vault.this.id
  key_id         = oci_kms_key.secrets.id
  secret_name    = "trendz"
  description    = "Trendz secrets for ${var.cluster_name}"

  secret_content {
    content_type = "BASE64"
    content = base64encode(jsonencode({
      PYTHON_EXECUTOR_SECRET = random_password.trendz_python_executor[0].result
    }))
  }
}
