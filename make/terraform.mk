# ------------------------------
# Terraform
# ------------------------------
TF = $(TERRAFORM) -chdir=$(TF_DIR)


# ------------------------------
##@ Commands
# ------------------------------
TF_COMMANDS := tf-init tf-plan tf-apply tf-destroy
$(TF_COMMANDS): tf-check

.PHONY: $(TF_COMMANDS)

tf-init: ## Initialize terraform project
	$(call load-env,$(TF) init)

tf-plan: ## Show changes that terraform will make to infra
	$(call load-env,$(TF) plan)

tf-apply: ## Apply desired state to infrastracture
	$(call load-env,$(TF) apply)

tf-destroy: ## Delete all objects managed by terraform
	$(call load-env,$(TF) destroy)


# ------------------------------
##@ Virtual Machines
# ------------------------------
TF_VM = module.vm["$(VM)"]

TF_VM_COMMANDS := tf-cloud-init tf-rebuild

.PHONY: $(TF_VM_COMMANDS)
$(TF_VM_COMMANDS): tf-check-vm

tf-cloud-init: ## Recreate cloud-init configuration
	$(call load-env,$(TF) apply \
		-replace='$(TF_VM).proxmox_virtual_environment_file.cloud_init')

tf-rebuild: ## Recreate virtual machine and cloud-init
	$(call load-env,$(TF) apply \
		-replace='$(TF_VM).proxmox_virtual_environment_file.cloud_init' \
		-replace='$(TF_VM).proxmox_virtual_environment_vm.this')


# ------------------------------
##@ Diagnostics
# ------------------------------
TF_DIAGNOSTICS := tf-output tf-apply-debug
$(TF_DIAGNOSTICS): tf-check

.PHONY: $(TF_DIAGNOSTICS)

tf-output: ## Checks current output of terraform config
	$(call load-env,$(TF) output)

tf-apply-debug: ## Apply changes with log debuging
	$(call load-env,TF_LOG_PROVIDER=DEBUG TF_LOG_PATH='$(TF_LOG_FILE)' $(TF) apply)


# ------------------------------
##@ Quality
# ------------------------------
TF_QUALITY := tf-validate tf-fmt tf-fmt-check

.PHONY: $(TF_QUALITY)

tf-validate: tf-check ## Validate if syntax is ok
	$(TF) validate

tf-fmt: ## Format indentations ect.
	$(TERRAFORM) fmt -recursive $(TF_ROOT_DIR)

tf-fmt-check: ## Check if formating is ok
	$(TERRAFORM) fmt -check -diff -recursive $(TF_ROOT_DIR)


# ------------------------------
# Prerequisites
# ------------------------------
.PHONY: tf-check tf-check-vm
tf-check:
	$(call require-command,$(TERRAFORM))
	$(call require-dir,$(TF_DIR))

tf-check-vm: tf-check
	$(call require-var,VM)
