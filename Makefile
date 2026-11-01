fusesoc := ./.venv/bin/fusesoc

setup_tools:
	bash scripts/setuptools.sh
	date > setup_tools


list_cores: setup_tools
	@$(fusesoc) list-cores


help:
	@echo "Mac Switch Makefile"
	@echo "> setup_tools: Setup tools for running this project"
	@echo "> list_cores: List cores"