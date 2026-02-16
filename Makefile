.ONESHELL:
DEST ?= .

ifneq ($(filter init,$(MAKECMDGOALS)),)
ifneq ($(word 2,$(MAKECMDGOALS)),)
NAME ?= $(word 2,$(MAKECMDGOALS))
$(eval $(word 2,$(MAKECMDGOALS)):;@:)
endif
endif

.PHONY: help
help:             ## Show available template-package commands.
	@echo "Usage: make <target>"
	@echo ""
	@echo "Targets:"
	@fgrep "##" Makefile | fgrep -v fgrep

.PHONY: init
init:             ## Generate a new project from ./template.
	@if [ -z "$(NAME)" ]; then \
		echo "Usage: make init NAME=my_project [DEST=/path/to/output]"; \
		echo "   or: make init my_project [DEST=/path/to/output]"; \
		exit 1; \
	fi
	@./scripts/init.sh "$(NAME)" "$(DEST)"

.PHONY: demo
demo:             ## Generate a demo project in /tmp.
	@./scripts/init.sh "demo-template" "/tmp"
