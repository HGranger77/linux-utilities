##@ Project Utilities
.PHONY: help build clean

help: ## Show this help message
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n make \033[36m<target>\033[0m\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

build: ## Build the project
	@echo "Building the project..."
	# Add your build commands here

clean: ## Clean the project
	@echo "Cleaning the project..."
	# Add your clean commands here


##@ Tests
.PHONY: test

test: ## Run tests
	@echo "Running tests..."
	# Add your test commands here


##@ Tools Setup
.PHONY: setup-shell setup-eza setup-fzf setup-uv setup-ffmpeg

setup-shell: ## Save this folder's path in ~/.env and load bash-setup from ~/.bashrc and ~/.profile
	@if grep -qs '^LINUX_UTILS_PATH=' "$$HOME/.env"; then \
		echo "~/.env already sets LINUX_UTILS_PATH: $$(grep '^LINUX_UTILS_PATH=' "$$HOME/.env" | tail -1)"; \
	else \
		printf 'LINUX_UTILS_PATH="%s"\n' "$(CURDIR)" >> "$$HOME/.env"; \
		echo "Added LINUX_UTILS_PATH to ~/.env"; \
	fi
	@for f in bashrc profile; do \
		if grep -qsF "bash-setup/$$f.sh" "$$HOME/.$$f"; then \
			echo "~/.$$f already loads bash-setup/$$f.sh"; \
		else \
			printf '\n# linux-utilities (make setup-shell)\n[ -f ~/.env ] && . ~/.env\nif [ -n "$$BASH_VERSION" ] && [ -f "$$LINUX_UTILS_PATH/bash-setup/%s.sh" ]; then\n    . "$$LINUX_UTILS_PATH/bash-setup/%s.sh"\nfi\n' $$f $$f >> "$$HOME/.$$f"; \
			echo "Added bash-setup/$$f.sh to ~/.$$f"; \
		fi; \
	done
	@echo "Open a new terminal to use it."

setup-eza: ## Install eza from its apt repository (uses sudo)
	sudo apt update
	sudo apt install -y gpg
	sudo mkdir -p /etc/apt/keyrings
	wget -qO- https://raw.githubusercontent.com/eza-community/eza/main/deb.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/gierens.gpg
	echo "deb [signed-by=/etc/apt/keyrings/gierens.gpg] http://deb.gierens.de stable main" | sudo tee /etc/apt/sources.list.d/gierens.list
	sudo chmod 644 /etc/apt/keyrings/gierens.gpg /etc/apt/sources.list.d/gierens.list
	sudo apt update
	sudo apt install -y eza

setup-fzf: ## Install or update fzf in ~/.fzf and enable it for bash
	if [ -d "$$HOME/.fzf" ]; then git -C "$$HOME/.fzf" pull --ff-only; else git clone --depth 1 https://github.com/junegunn/fzf.git "$$HOME/.fzf"; fi
	"$$HOME/.fzf/install" --key-bindings --completion --update-rc --no-zsh --no-fish

setup-uv: ## Install or update uv, which vc needs
	script="$$(wget -qO- https://astral.sh/uv/install.sh)" && printf '%s\n' "$$script" | sh

setup-ffmpeg: ## Install ffmpeg with apt (uses sudo)
	sudo apt update
	sudo apt install -y ffmpeg
