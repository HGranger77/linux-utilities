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
.PHONY: setup-eza setup-fzf setup-uv setup-ffmpeg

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
