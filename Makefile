FUSESOC := ./.venv/bin/fusesoc
# FUSESOC := fusesoc
BUILD_DIR := ./build
ORG := hsve
PROJECT := macswitch
PDF_STYLESHEET := ./buildpdf/mdstyles/styles/minimal.css
# or ./buildpdf/markdown.css/themes/stain.css

.PHONY: list_cores clean very_clean gen_support test_%s

all: help

default: help

setup_tools:
	bash scripts/setuptools.sh
	date > setup_tools

list_cores: setup_tools
	@$(FUSESOC) list-cores

fusesoc.conf:
	@echo "[main]" > fusesoc.conf
	@echo "build_root = ./build" >> fusesoc.conf
	@echo "cache_root = ./.cache" >> fusesoc.conf
	@echo "" >> fusesoc.conf
	@echo "# actual library (do not use --cores-root, it it will double count everything)" >> fusesoc.conf
	@echo "[library.macswitch]" >> fusesoc.conf
	@echo "location = ./rtl" >> fusesoc.conf
	@echo "sync-type = local" >> fusesoc.conf
	@echo "" >> fusesoc.conf
	@echo "[library.macswitchsyn]" >> fusesoc.conf
	@echo "location = ./syn" >> fusesoc.conf
	@echo "sync-type = local" >> fusesoc.conf
	@echo "" >> fusesoc.conf
	@echo "# support stuff" >> fusesoc.conf
	@echo "[library.support]" >> fusesoc.conf
	@echo "location = ./scripts/support" >> fusesoc.conf
	@echo "sync-type = local" >> fusesoc.conf
	@echo "" >> fusesoc.conf

setup_ececomp: fusesoc.conf setup_tools gen_support
	@echo "" >> fusesoc.conf
	@echo "[library.ece337:tech:AMI_05_LIB]" >> fusesoc.conf
	@echo "location = /home/ecegrid/a/ece337/summer24-refactor/tech/ami05" >> fusesoc.conf
	@echo "sync-type = local" >> fusesoc.conf
	@echo "" >> fusesoc.conf
	@mkdir -p build
	date > setup_ececomp

setup_local: setup_tools fusesoc.conf gen_support
	bash ./scripts/setuplocalsyn.sh
	@echo "" >> fusesoc.conf
	@echo "[library.ece337:tech:AMI_05_LIB]" >> fusesoc.conf
	@echo "location = ./synlib" >> fusesoc.conf
	@echo "sync-type = local" >> fusesoc.conf
	@echo "" >> fusesoc.conf
	@mkdir -p build
	date > setup_local

# cleaners
clean:
	rm -rf build syn

veryclean: clean
	rm -rf synlib .venv .cache fusesoc.conf build syn
	# remove targets
	rm -f setup_local setup_ececomp setup_tools
	# remove the cores that are generated
	find rtl -type f -name "*.core" -delete
	# remove pdf stuff
	rm -rf buildpdf

# should be able to run multiple times and not interfere (by overwrite)
gen_support: setup_tools
	.venv/bin/python3 scripts/gen_support.py

# picks up core locations thorugh fusesoc.conf
# default command: fusesoc run --build-root $(BUILD) --setup --build --target $(2) --tool $(3) $(MG):$(COURSE):$(1)
synall:
	@PYTHONPATH="." .venv/bin/python3 scripts/syn_all.py

syn_%:
	@# create syn dir
	@mkdir -p syn
	@$(FUSESOC) run --build-root $(BUILD_DIR) --setup --build --run --target syn --tool design_compiler $(ORG):$(PROJECT):$*
	@# "prepare" the synth output into ./syn
	@./scripts/prepare_syn.sh $*

lint_%:
	@$(FUSESOC) run --build-root $(BUILD_DIR) --setup --build --run --target lint --tool verilator $(ORG):$(PROJECT):$*

vsim_%:
	@$(FUSESOC) run --build-root $(BUILD_DIR) --setup --build --run --target sim --tool verilator $(ORG):$(PROJECT):$*

vsim_%_src:
	@$(FUSESOC) run --build-root $(BUILD_DIR) --setup --build --run --target sim --tool verilator $(ORG):$(PROJECT):$*

qsim_%:
	@$(FUSESOC) run --build-root $(BUILD_DIR) --setup --build --run --target sim --tool modelsim $(ORG):$(PROJECT):$*


qsim_%_src:
	@$(FUSESOC) run --build-root $(BUILD_DIR) --setup --build --run --target sim --tool modelsim $(ORG):$(PROJECT):$*

qsim_%_syn:
	@$(FUSESOC) run --build-root $(BUILD_DIR) --setup --build --run --target syn_sim --tool modelsim $(ORG):$(PROJECT):$*

qsimgui_%:
	@$(FUSESOC) run --build-root $(BUILD_DIR) --setup --build --target sim --tool modelsim $(ORG):$(PROJECT):$*
	@$(MAKE) -C "$(BUILD_DIR)/$(ORG)_$(PROJECT)_$*_1.0.0/sim-modelsim" run-gui

qsimgui_%_syn:
	@$(FUSESOC) run --build-root $(BUILD_DIR) --setup --build --target syn_sim --tool modelsim $(ORG):$(PROJECT):$*
	@$(MAKE) -C "$(BUILD_DIR)/$(ORG)_$(PROJECT)_$*_1.0.0/syn_sim-modelsim" run-gui

setup_pdf:
	# delete buildpdf if it exists
	@rm -rf ./buildpdf
	@mkdir -p ./buildpdf
	# clone stylesheets
	@git clone https://github.com/lostatc/markdown.css ./buildpdf/markdown.css
	@git clone https://github.com/Capitalmind/md2pdf ./buildpdf/mdstyles
	@date > setup_pdf
	@echo "Make sure you have pandoc and weasyprint installed"
	@echo "eg. sudo pacman -S pandoc-cli python-weasyprint"
	@echo " or sudo apt install pandoc weasyprint"
	@pandoc --version
	@weasyprint --version

docs/deliverables/%.pdf:
	@pandoc -f gfm docs/deliverables/$*.md -o buildpdf/$*.pdf --pdf-engine=weasyprint --css="$(PDF_STYLESHEET)"
	@echo "finished $*.md"

docs/%.pdf:
	@pandoc -f gfm docs/$*.md -o buildpdf/$*.pdf --pdf-engine=weasyprint --css="$(PDF_STYLESHEET)"
	@echo "finished $*.md"

documentation_pdf: docs/documentation.pdf

verif_plan: docs/documentation.pdf docs/verifplan.pdf docs/deliverables/verifplanforeword.pdf
	@echo "Creating verification plan"
	@pdfunite buildpdf/verifplanforeword.pdf buildpdf/verifplan.pdf buildpdf/documentation.pdf buildpdf/ms_prelim_verification_plan.pdf

# ... compressed archive ... contains all the source files necessary to run your CDL (source and testbenches).
cdl_submission:
	@rm -rf macswitch_cdl
	@mkdir -p macswitch_cdl
	@# dump a description file in there
	@echo "MAC Switch (macswitch) Group C15 CDL" >> macswitch_cdl/info.txt
	@echo "Simon X, Vlad B, Hubert Y" >> macswitch_cdl/info.txt
	@# copy everything that is needed
	@cp -r rtl macswitch_cdl
	@cp -r scripts macswitch_cdl
	@cp -r tools macswitch_cdl
	@cp Makefile macswitch_cdl
	@cp requirements.txt macswitch_cdl
	@# zip it up
	@zip -r macswitch_cdl.zip macswitch_cdl

# simulation tools
sim_base:
	PYTHONPATH="." .venv/bin/python3 tools/sim/main.py

# data tools
gen_data:
	@mkdir -p tmpdata
	@mkdir -p tmpdata/basic
	@scripts/packettool.sh -o r tmpdata/basic/basic

# performance hacking
max_perf: gen_support
	@find rtl -type f -name '*.tcl' -exec sed -i 's/# create_clock clk -name clk -period <clock period in ns>/create_clock clk -name clk -period 1.00/' {} +
	@find rtl -type f -name '*.tcl' -exec sed -i 's/medium/high/' {} +

reasonable_perf: gen_support
	@find rtl -type f -name '*.tcl' -exec sed -i 's/# create_clock clk -name clk -period <clock period in ns>/create_clock clk -name clk -period 10.00/' {} +
	@find rtl -type f -name '*.tcl' -exec sed -i 's/medium/high/' {} +

slow_perf: gen_support
	@find rtl -type f -name '*.tcl' -exec sed -i 's/# create_clock clk -name clk -period <clock period in ns>/create_clock clk -name clk -period 20.00/' {} +
	@find rtl -type f -name '*.tcl' -exec sed -i 's/medium/high/' {} +

print_stats:
	@./scripts/stats.sh

help:
	@echo "Mac Switch Makefile"
	@echo "Getting Started:"
	@echo "On ececomp: make setup_ececomp"
	@echo "On any other machine: make setup_local"
	@echo ""
	@echo "Project Management:"
	@echo "> setup_local: Setup for use on local machine"
	@echo "> setup_ececomp: Setup for use on ececomp"
	@echo "> setup_tools: Setup tools for running this project"
	@echo "> list_cores: List cores"
	@echo "> gen_support: Generate core files from cores.txt"
	@echo "> clean: Clean build related outputs"
	@echo "> veryclean: Clean build related outputs AND project setup"
	@echo ""
	@echo "Build & Sim:"
	@echo "> synall: synthesize every known module (with exceptions for data only modules)"
	@echo "> syn_<module>: synthesize module using design compiler"
	@echo "> ysyn_<module>: (NOT IMPLEMENTED) synthesize module using yosys"
	@echo "> lint_<module>: Lint source sv using verilator"
	@echo "> vsim_<module>: Simulate source sv using verilator"
	@echo "> vsim_<module>_src: (alias for vsim_<module>) Simulate source sv using verilator"
	@echo "> qsim_<module>: (alias for qsim_<module>) Simulate source sv using questasim (cli only)"
	@echo "> qsim_<module>_src: (alias for qsim_<module>) Simulate source sv using questasim (cli only)"
	@echo "> qsimgui_<module>: Simulate source sv using questasim w/ gui"
	@echo "> qsimgui_<module>_src: (alias for qsimgui_<module>) Simulate source sv using questasim w/ gui"
	@echo ""
	@echo "Produce submission artifacts (./buildpdf):"
	@echo "> setup_pdf: setup some things to produce nice-ish pdfs"
	@echo "> documentation_pdf: Export just documentation.md"
	@echo "> verif_plan: export the submission for the verification plan"
	@echo "> cdl_submission: export the sources, test benches, and build system into a zip for submisison at CDL time"
	@echo ""
	@echo "Functional Sim & Data:"
	@echo "> sim_base: Run a basic simulation"
	@echo "> gen_data: Generate some test data"
	@echo ""
	@echo "Synthesis tweaking (regens & edits tcl files):"
	@echo "> max_perf: make synthesis use very tight constraints (1GHz, will fail)"
	@echo "> reasonable_perf: make synthesis use tight constraints (100MHz target)"
	@echo "> slow_perf: make synthesis use loose constraints constraints (50MHz target)"
	@echo ""
	@echo "Stats:"
	@echo "> print_stats: Print some neat stats about this project"
	@echo ""
