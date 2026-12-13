# Makefile for managing the Marp presentation project

# Detect the operating system for clean command
# Windows uses 'rmdir' while Unix-like systems use 'rm -rf'

help:
	@echo   make clean    Remove the distribution directory
	@echo   make install  Install Marp dependencies
	@echo   make install-task  Installer la tâche quotidienne de téléchargement des PDF [DEST=dossier]
	@echo   make build    Build the Marp presentation
	@echo   make rss      Mettre à jour le flux RSS des PDF déjà générés
	@echo   make format   Format the presentation source
	@echo   make serve    Start the Marp development server

clean:
ifeq ($(OS),Windows_NT)
	@if exist dist rmdir /S /Q dist
else
	rm -rf dist
endif

install:
	corepack pnpm@12 install --frozen-lockfile

install-task:
ifeq ($(OS),Windows_NT)
	powershell -NoProfile -ExecutionPolicy Bypass -File scripts/install-download-task.ps1 $(if $(DEST),-Destination "$(DEST)")
else
	$(if $(DEST),printf '%s\n' "$(DEST)" |) bash scripts/install-download-task.sh
endif

build:
	corepack pnpm@12 build

rss:
	node scripts/update-rss.js

format:
	corepack pnpm@12 format

serve:
	corepack pnpm@12 dev
