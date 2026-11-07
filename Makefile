fusesoc := ./.venv/bin/fusesoc

setup_tools:
	bash scripts/setuptools.sh
	date > setup_tools


list_cores: setup_tools
	@$(fusesoc) list-cores

fusesoc.conf:
	@echo "[main]" > fusesoc.conf
	@echo "build_root = ./build" >> fusesoc.conf
	@echo "cache_root = ./.cache" >> fusesoc.conf
	@echo "" >> fusesoc.conf
	@echo "[library.macswitch]" >> fusesoc.conf
	@echo "location = ./rtl" >> fusesoc.conf
	@echo "sync-type = local" >> fusesoc.conf
	@echo "" >> fusesoc.conf

setup_ececomp: fusesoc.conf setup_tools gen_support
	@echo "" >> fusesoc.conf
	@echo "[library.ece337:tech:AMI_05_LIB]" >> fusesoc.conf
	@echo "location = /home/ecegrid/a/ece337/summer24-refactor/tech/ami05" >> fusesoc.conf
	@echo "sync-type = local" >> fusesoc.conf
	date > setup_ececomp

setup_local: setup_tools fusesoc.conf gen_support
	./scripts/setuplocalsyn.sh
	@echo "" >> fusesoc.conf
	@echo "[library.ece337:tech:AMI_05_LIB]" >> fusesoc.conf
	@echo "location = ./synlib" >> fusesoc.conf
	@echo "sync-type = local" >> fusesoc.conf
	date > setup_local

# cleaners
clean:
	rm -rf build

veryclean: clean
	rm -rf synlib .venv .cache fusesoc.conf 
	# remove targets
	rm -f setup_local setup_ececomp setup_tools
	# remove the cores that are generated
	find rtl -type d -name "core" -prune -exec rm -rf {} +

# should be able to run multiple times and not interfere (by overwrite)
gen_support: setup_tools
	.venv/bin/python3 scripts/gen_support.py

help:
	@echo "Mac Switch Makefile"
	@echo "> setup_local: Setup for use on local machine"
	@echo "> setup_ececomp: Setup for use on ececomp"
	@echo "> setup_tools: Setup tools for running this project"
	@echo "> list_cores: List cores"
	@echo "> gen_support: Generate core files from cores.txt"
	@echo "> clean: Clean build related outputs"
	@echo "> veryclean: Clean build related outputs AND project setup"