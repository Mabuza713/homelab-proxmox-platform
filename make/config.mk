# ------------------------------
# Directories
# ------------------------------
ROOT_DIR := $(CURDIR)

TF_ROOT_DIR = $(ROOT_DIR)/terraform
TF_DIR = $(TF_ROOT_DIR)/environments/$(ENV)
TF_STATE_DIR = $(TF_ROOT_DIR)/state/$(ENV)



# ------------------------------
# Files
# ------------------------------
TF_LOG_FILE = $(TF_STATE_DIR)/apply.log



# ------------------------------
# Environment
# ------------------------------
ENV ?= dev
ENV_FILE := $(ROOT_DIR)/secrets/homelab.env

# ------------------------------
# Tools
# ------------------------------
TERRAFORM ?= terraform
