.PHONY: help
help:
	@echo "Usage: make <target>"
	@echo ""
	@echo "Development:"
	@echo "  run                Start zigbee2mqtt locally"
	@echo "  install            Install pnpm dependencies"
	@echo "  build              Build TypeScript"
	@echo "  test               Run tests"
	@echo "  lint               Run linter"
	@echo ""
	@echo "Binary Build:"
	@echo "  pkg                Build binary for current platform"
	@echo "  pkg-linux          Build for Linux x64"
	@echo "  pkg-linux-arm      Build for Linux ARM64"
	@echo "  pkg-macos          Build for macOS x64"
	@echo "  pkg-macos-arm      Build for macOS ARM64"
	@echo "  pkg-all            Build for all platforms"
	@echo ""
	@echo "Deployment (Linux - systemd):"
	@echo "  deploy             Install binary + systemd service"
	@echo "  uninstall          Remove binary + systemd service"
	@echo "  update             Update binary and restart service"
	@echo "  restart            Restart service"
	@echo "  stop               Stop service"
	@echo "  status             Show service status"
	@echo "  logs               Follow service logs"

# Configuration
APP_NAME = zigbee2mqtt
INSTALL_DIR ?= /opt/zigbee2mqtt
SERVICE_NAME = zigbee2mqtt

# Development
.PHONY: run
run:
	pnpm start

.PHONY: install
install:
	pnpm install --frozen-lockfile

.PHONY: build
build:
	pnpm run build

.PHONY: test
test:
	pnpm test

.PHONY: lint
lint:
	pnpm run check

# Binary Build (Single Binary)
.PHONY: pkg
pkg:
	pnpm run pkg

.PHONY: pkg-linux
pkg-linux:
	pnpm run pkg:linux

.PHONY: pkg-linux-arm
pkg-linux-arm:
	pnpm run pkg:linux-arm

.PHONY: pkg-macos
pkg-macos:
	pnpm run pkg:macos

.PHONY: pkg-macos-arm
pkg-macos-arm:
	pnpm run pkg:macos-arm

.PHONY: pkg-all
pkg-all:
	pnpm run pkg

# Deployment (Linux - systemd)
.PHONY: deploy
deploy:
	@echo "==> Installing $(APP_NAME) binary..."
	@if [ ! -f zigbee2mqtt ] && [ ! -f zigbee2mqtt-linux-x64 ] && [ ! -f zigbee2mqtt-linux-arm64 ]; then \
		echo "Error: No binary found. Build with 'make pkg-linux' or download from releases first."; \
		exit 1; \
	fi
	sudo mkdir -p $(INSTALL_DIR)
	@if [ -f zigbee2mqtt ]; then \
		sudo cp zigbee2mqtt $(INSTALL_DIR)/zigbee2mqtt; \
	elif [ -f zigbee2mqtt-linux-x64 ]; then \
		sudo cp zigbee2mqtt-linux-x64 $(INSTALL_DIR)/zigbee2mqtt; \
	elif [ -f zigbee2mqtt-linux-arm64 ]; then \
		sudo cp zigbee2mqtt-linux-arm64 $(INSTALL_DIR)/zigbee2mqtt; \
	fi
	sudo chmod +x $(INSTALL_DIR)/zigbee2mqtt
	@echo ""
	@echo "==> Creating data directory..."
	sudo mkdir -p $(INSTALL_DIR)/data
	@if [ ! -f $(INSTALL_DIR)/data/configuration.yaml ]; then \
		echo "# Zigbee2MQTT Configuration" | sudo tee $(INSTALL_DIR)/data/configuration.yaml; \
		echo "homeassistant: true" | sudo tee -a $(INSTALL_DIR)/data/configuration.yaml; \
		echo "permit_join: false" | sudo tee -a $(INSTALL_DIR)/data/configuration.yaml; \
		echo "mqtt:" | sudo tee -a $(INSTALL_DIR)/data/configuration.yaml; \
		echo "  base_topic: zigbee2mqtt" | sudo tee -a $(INSTALL_DIR)/data/configuration.yaml; \
		echo "  server: mqtt://localhost" | sudo tee -a $(INSTALL_DIR)/data/configuration.yaml; \
		echo "serial:" | sudo tee -a $(INSTALL_DIR)/data/configuration.yaml; \
		echo "  port: /dev/ttyUSB0" | sudo tee -a $(INSTALL_DIR)/data/configuration.yaml; \
		echo "frontend:" | sudo tee -a $(INSTALL_DIR)/data/configuration.yaml; \
		echo "  port: 8080" | sudo tee -a $(INSTALL_DIR)/data/configuration.yaml; \
		echo ""; \
		echo "!!! Edit $(INSTALL_DIR)/data/configuration.yaml with your settings"; \
	fi
	@echo ""
	@echo "==> Installing systemd service..."
	@echo "[Unit]" | sudo tee /etc/systemd/system/$(SERVICE_NAME).service
	@echo "Description=Zigbee2MQTT Bridge" | sudo tee -a /etc/systemd/system/$(SERVICE_NAME).service
	@echo "After=network.target" | sudo tee -a /etc/systemd/system/$(SERVICE_NAME).service
	@echo "" | sudo tee -a /etc/systemd/system/$(SERVICE_NAME).service
	@echo "[Service]" | sudo tee -a /etc/systemd/system/$(SERVICE_NAME).service
	@echo "Type=simple" | sudo tee -a /etc/systemd/system/$(SERVICE_NAME).service
	@echo "WorkingDirectory=$(INSTALL_DIR)" | sudo tee -a /etc/systemd/system/$(SERVICE_NAME).service
	@echo "Environment=ZIGBEE2MQTT_DATA=$(INSTALL_DIR)/data" | sudo tee -a /etc/systemd/system/$(SERVICE_NAME).service
	@echo "ExecStart=$(INSTALL_DIR)/zigbee2mqtt" | sudo tee -a /etc/systemd/system/$(SERVICE_NAME).service
	@echo "Restart=always" | sudo tee -a /etc/systemd/system/$(SERVICE_NAME).service
	@echo "RestartSec=10" | sudo tee -a /etc/systemd/system/$(SERVICE_NAME).service
	@echo "" | sudo tee -a /etc/systemd/system/$(SERVICE_NAME).service
	@echo "[Install]" | sudo tee -a /etc/systemd/system/$(SERVICE_NAME).service
	@echo "WantedBy=multi-user.target" | sudo tee -a /etc/systemd/system/$(SERVICE_NAME).service
	@echo ""
	sudo systemctl daemon-reload
	sudo systemctl enable $(SERVICE_NAME)
	sudo systemctl start $(SERVICE_NAME)
	@echo ""
	@echo "==> Done! Service is running."
	@echo "    Config: $(INSTALL_DIR)/data/configuration.yaml"
	@echo "    Logs:   sudo journalctl -u $(SERVICE_NAME) -f"

.PHONY: uninstall
uninstall:
	sudo systemctl stop $(SERVICE_NAME) || true
	sudo systemctl disable $(SERVICE_NAME) || true
	sudo rm -f /etc/systemd/system/$(SERVICE_NAME).service
	sudo systemctl daemon-reload
	sudo rm -rf $(INSTALL_DIR)
	@echo "Uninstalled $(SERVICE_NAME)"

.PHONY: update
update:
	@echo "==> Updating $(APP_NAME) binary..."
	@if [ ! -f zigbee2mqtt ] && [ ! -f zigbee2mqtt-linux-x64 ] && [ ! -f zigbee2mqtt-linux-arm64 ]; then \
		echo "Error: No binary found. Build with 'make pkg-linux' or download from releases first."; \
		exit 1; \
	fi
	@if [ -f zigbee2mqtt ]; then \
		sudo cp zigbee2mqtt $(INSTALL_DIR)/zigbee2mqtt; \
	elif [ -f zigbee2mqtt-linux-x64 ]; then \
		sudo cp zigbee2mqtt-linux-x64 $(INSTALL_DIR)/zigbee2mqtt; \
	elif [ -f zigbee2mqtt-linux-arm64 ]; then \
		sudo cp zigbee2mqtt-linux-arm64 $(INSTALL_DIR)/zigbee2mqtt; \
	fi
	sudo chmod +x $(INSTALL_DIR)/zigbee2mqtt
	sudo systemctl restart $(SERVICE_NAME)
	@echo "==> Updated and restarted $(SERVICE_NAME)"

.PHONY: restart
restart:
	sudo systemctl restart $(SERVICE_NAME)

.PHONY: stop
stop:
	sudo systemctl stop $(SERVICE_NAME)

.PHONY: status
status:
	sudo systemctl status $(SERVICE_NAME)

.PHONY: logs
logs:
	sudo journalctl -u $(SERVICE_NAME) -f
