CLAUDE_DIR ?= $(HOME)/.claude

.PHONY: link lint

## link: symlink skills, agents, commands, and workflows into CLAUDE_DIR (override: make link CLAUDE_DIR=/path)
link:
	@scripts/link.sh "$(CLAUDE_DIR)"

## lint: validate skills, agents, and commands
lint:
	@scripts/lint.sh
