.PHONY: install
install:
	stow -S */ --adopt

.PHONY: lint
lint: lint-lua lint-yaml lint-markdown

.PHONY: lint-lua
lint-lua:
	@echo "Running stylua..."
	@docker compose run -q --rm stylua ./stylua \
		--check \
		--allow-hidden \
		--output-format=summary \
		-f /data/formatters/.config/stylua/stylua.toml \
		/data/

.PHONY: lint-yaml
lint-yaml:
	@echo "Running yamllint..."
	@docker compose run -q --rm yamllint yamllint \
		--config-file ./formatters/.config/yamllint/config \
		.

.PHONY: lint-markdown
lint-markdown:
	@echo "Running markdownlint..."
	@docker compose run -q --rm markdownlint mdl \
		--config ./formatters/.config/markdownlint/mdlrc \
		.

.PHONY: lint-json
lint-json:
	@echo "Running jsonlint..."
	@docker compose run -q --rm jsonlint jsonlint \
		--config ./formatters/.config/jsonlint/jsonlintrc.json \
		.

.PHONY: styles-vale
styles-vale:
	@docker compose run -q --rm -v /etc/passwd:/etc/passwd:ro -v /etc/group:/etc/group:ro -u $(shell id -u) vale sync

.PHONY: lint-vale
lint-vale:
	@echo "Running vale..."
	@docker compose run -q --rm vale ./src/


.PHONY: lint-python
lint-python:
	@docker compose run -q --rm pylint pylint --recursive=y persistent=n .

.PHONY: lint-shell
lint-shell:
	@docker compose run -q --rm shellcheck shellcheck .
