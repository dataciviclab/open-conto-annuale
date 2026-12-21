PYTHON ?= python3
TOOLKIT = toolkit

# Selezione anni: vuoto = tutti gli anni configurati (2011-2024);
# "latest" = ultimo anno configurato (2024); oppure lista esplicita
# comma-separated (es. 2024,2023). Controlla sia extract-dati sia i run
# toolkit; in CI può arrivare da DCL_PIPELINE_YEARS.
YEARS ?= $(DCL_PIPELINE_YEARS)

# Anni coperti dagli ZIP annuali {year}Tutto.zip dei dataset base. Aggiornare
# qui quando esce un nuovo anno (i support restano all'anno corrente).
ALL_YEARS := 2011 2012 2013 2014 2015 2016 2017 2018 2019 2020 2021 2022 2023 2024

comma := ,
empty :=
space := $(empty) $(empty)
YEARS_CLEAN := $(strip $(YEARS))
YEARS_CLI := $(subst $(space),$(comma),$(YEARS_CLEAN))

ifeq ($(YEARS_CLEAN),latest)
  EXTRACT_YEARS := $(lastword $(ALL_YEARS))
  YEAR_FLAG := --years latest
else ifneq ($(YEARS_CLEAN),)
  EXTRACT_YEARS := $(subst $(comma),$(space),$(YEARS_CLI))
  YEAR_FLAG := --years "$(YEARS_CLI)"
else
  EXTRACT_YEARS := $(ALL_YEARS)
  YEAR_FLAG :=
endif

# --- Layer del repo ---------------------------------------------------------
#   support/   anagrafiche (seed): girano prima dei dataset
#   datasets/  14 dataset base (leggono i CSV da _local/seed/dati/{year}/)
#   compose/   dataset derivato (legge i mart dei dataset base)
SUPPORT := $(shell find support -name dataset.yml 2>/dev/null | sort)
DATASETS := $(shell find datasets -name dataset.yml 2>/dev/null | sort)

SUPPORT_BATCH := .tmp/support.txt
DATASET_BATCH := .tmp/datasets.txt
CHECK_BATCH := .tmp/check.txt

.PHONY: extract-dati seeds run run-all run-raw run-clean run-mart compose \
        check registry clean clean-runs verify help FORCE

$(SUPPORT_BATCH): FORCE
	@mkdir -p .tmp
	@printf '%s\n' $(SUPPORT) > $@

$(DATASET_BATCH): FORCE
	@mkdir -p .tmp
	@printf '%s\n' $(DATASETS) > $@

$(CHECK_BATCH): FORCE
	@mkdir -p .tmp
	@printf '%s\n' $(SUPPORT) $(DATASETS) > $@

# --- Download + estrazione dati (unico script, 1 ZIP per anno) --------------

extract-dati:
	$(PYTHON) scripts/extract_dati.py $(EXTRACT_YEARS)

# --- Seeds (anagrafiche) ----------------------------------------------------

seeds: $(SUPPORT_BATCH)
	@if grep -q . $(SUPPORT_BATCH); then \
		$(TOOLKIT) run --batch $(SUPPORT_BATCH) --step all; \
	else \
		echo "Nessun support dataset"; \
	fi

# --- Dataset ----------------------------------------------------------------

run-all: extract-dati seeds $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step all $(YEAR_FLAG)

run: run-all

# Fasi del batch completa: richiedono gli input del layer in locale
# (raw: seed estratti; clean: raw; mart: clean).
run-raw: extract-dati $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step raw $(YEAR_FLAG)

run-clean: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step clean $(YEAR_FLAG)

run-mart: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step mart $(YEAR_FLAG)

# Singolo dataset: make run/<slug> (compat: make run-<slug>)
# I support sono garantiti da resolve_and_run_support (ADR-005).
run/% run-%: extract-dati
	@$(TOOLKIT) run --config datasets/$*/dataset.yml $(YEAR_FLAG)

status/% status-%:
	@$(TOOLKIT) inspect runs --config datasets/$*/dataset.yml

# --- Validazione config -----------------------------------------------------

# Preflight aggregato su support + dataset (tutti gli anni configurati).
check: $(CHECK_BATCH)
	@$(TOOLKIT) run preflight --batch $(CHECK_BATCH)

# --- Registry ---------------------------------------------------------------

registry:
	$(TOOLKIT) registry build --prefix conto-annuale --write

# --- Compose ----------------------------------------------------------------

# Legge i mart dei 13 dataset base: gira dopo `make run-all`.
compose:
	$(TOOLKIT) run --config compose/contorno-comparti/dataset.yml

# --- Pulizia -----------------------------------------------------------------

clean:
	rm -rf out/data/ .tmp/

clean-runs:
	rm -rf out/data/_runs/

# --- Verify -----------------------------------------------------------------

verify:
	$(PYTHON) scripts/verify_output.py --all --year 2024
	$(PYTHON) scripts/verify_output.py --all --year 2023

FORCE:

help:
	@echo "open-conto-annuale — Makefile (toolkit)"
	@echo ""
	@echo "  make extract-dati               scarica/estrae gli ZIP degli anni scelti"
	@echo "  make seeds                      batch delle anagrafiche (support)"
	@echo "  make run-all | run              seeds + batch dei 14 dataset base"
	@echo "  make run-raw|run-clean|run-mart  batch dei dataset base su un solo layer"
	@echo "  make run/<slug>                 pipeline di un dataset (es. run/assenze)"
	@echo "  make compose                    compose contorno-comparti (dopo run-all)"
	@echo "  make check                      preflight aggregato (support + dataset)"
	@echo "  make verify                     smoke output (2024 e 2023)"
	@echo "  make registry                   aggiorna registry/registry.json"
	@echo "  make clean | clean-runs         pulizia output / run record"
	@echo ""
	@echo "Variabili: YEARS=latest|2024,2023 (default: tutti gli anni; vale per extract-dati e run)"
