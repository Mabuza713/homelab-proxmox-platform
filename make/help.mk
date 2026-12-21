.DEFAULT_GOAL := help

# used ai here
.PHONY: help
help:
	@color=0; [ -t 1 ] && [ -z "$$NO_COLOR" ] && [ "$$TERM" != dumb ] && color=1; \
	awk -v color="$$color" -F ':.*## ' '\
		function paint(text, code) { return color ? "\033[" code "m" text "\033[0m" : text } \
		BEGIN { \
			print paint("Homelab Proxmox Platform", "1;37"); \
			print "\nUsage: make <target> [ENV=dev] [VM=<name>]"; \
		} \
		/^##@ / { print "\n" paint(substr($$0, 5), "1;33") } \
		/^[[:alnum:]_-]+:.*## / { print "  " paint(sprintf("%-18s", $$1), 36), $$2 } \
	' $(MAKEFILE_LIST)
