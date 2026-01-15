# LaTeX build configuration
SRC_DIR = src
BUILD_DIR = build
OUT_DIR = out
TEX_FILES := $(wildcard $(SRC_DIR)/*.tex)
PDF_FILES := $(patsubst $(SRC_DIR)/%.tex,$(BUILD_DIR)/%.pdf,$(TEX_FILES))

# Docker commands
DOCKER_COMPOSE = docker compose
XELATEX = /usr/bin/xelatex

# Default target builds every TeX source in src/
all: $(BUILD_DIR) $(OUT_DIR) $(PDF_FILES)
	@$(if $(PDF_FILES), echo "Built PDFs: $(PDF_FILES)", echo "No TeX sources found in $(SRC_DIR)")
	@for pdf in $(PDF_FILES); do \
		mv "$$pdf" $(OUT_DIR)/ && chmod 666 $(OUT_DIR)/$$(basename $$pdf); \
	done
	@echo "Moved PDFs to $(OUT_DIR)/"

# Ensure build directory exists
$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

# Ensure output directory exists
$(OUT_DIR):
	mkdir -p $(OUT_DIR)

# Pattern rule to build PDFs from TeX sources
$(BUILD_DIR)/%.pdf: $(SRC_DIR)/%.tex | $(BUILD_DIR)
	$(DOCKER_COMPOSE) run --rm latex $(XELATEX) -output-directory=$(BUILD_DIR) $<
	$(DOCKER_COMPOSE) run --rm latex $(XELATEX) -output-directory=$(BUILD_DIR) $<

# Clean build files
clean:
	rm -rf $(BUILD_DIR) $(OUT_DIR)
	$(DOCKER_COMPOSE) down

# Watch for changes and rebuild inside the container
watch-container: $(BUILD_DIR)
	@echo "Watching $(SRC_DIR) for changes inside the container..."
	@mkdir -p $(OUT_DIR) && chmod 777 $(OUT_DIR)
	@inotifywait -m -e modify -e create $(SRC_DIR) --include '.*\.tex$$' --format '%f' | while read -r changed_file; do \
		echo "Building $$changed_file..."; \
		$(XELATEX) -output-directory=$(BUILD_DIR) $(SRC_DIR)/$$changed_file && \
		$(XELATEX) -output-directory=$(BUILD_DIR) $(SRC_DIR)/$$changed_file && \
		mv "$(BUILD_DIR)/$${changed_file%.tex}.pdf" $(OUT_DIR)/ && \
		chmod 666 "$(OUT_DIR)/$${changed_file%.tex}.pdf" && \
		echo "Successfully built and moved $$changed_file"; \
	done

# Start live preview using Docker Compose
watch:
	$(DOCKER_COMPOSE) up

.PHONY: all clean watch watch-container
