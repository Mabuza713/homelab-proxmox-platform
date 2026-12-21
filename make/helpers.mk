# Checks wheteher the command is on the system
define require-command
	@command -v $(1) >/dev/null 2>&1 || { echo "[ERROR] Required command '$(1)' not found"; exit 1; }
endef

# Cheks if file is existing in defined path
define require-file
	@if [ ! -f "$1" ]; then \
		echo "[ERROR] Required file $1 does not exist" >&2; \
	    exit 1; \
	fi
endef

# Check wheteher directory is present
define require-dir
	@if [ ! -d "$1" ]; then \
		echo "[ERROR] Required directory $1 does not exist" >&2; \
	    exit 1; \
	fi
endef

# Checks for important variables
define require-var
	@if [ -z "$($1)" ]; then \
		echo "[ERROR] Required variable $1 is not present" >&2; \
	    exit 1; \
	fi
endef

# Loads env variables
define load-env
	$(call require-var,ENV_FILE)
	$(call require-file,$(ENV_FILE))

	@set -a && \
	. '$(ENV_FILE)' && \
	set +a && \
	$(1)
endef

.PHONY: test
test:
	$(call load-env,echo 'tst')
