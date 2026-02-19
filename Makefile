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
	@echo "Deployment (Linux):"
	@echo "  deploy             Full deploy (system deps + app + autostart)"
	@echo "  update             Update app (git pull + pnpm install + restart)"
	@echo "  restart            Restart pm2 server"
	@echo "  stop               Stop pm2 server"
	@echo "  status             Show pm2 status"
	@echo "  logs               Follow pm2 logs"

# Configuration
APP_NAME = zigbee2mqtt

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

# Deployment (Linux)
.PHONY: deploy
deploy:
	@echo "==> Installing system dependencies..."
	sudo apt-get update
	sudo apt-get install -y curl git make g++ gcc libsystemd-dev
	curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
	sudo apt-get install -y nodejs
	sudo corepack enable
	sudo npm i -g pm2
	@echo ""
	@echo "==> Installing pnpm dependencies..."
	pnpm install --frozen-lockfile
	@echo ""
	@echo "==> Starting pm2 server..."
	pm2 start pnpm --name "$(APP_NAME)" -- start
	@echo ""
	@echo "==> Configuring autostart..."
	pm2 startup
	@echo ""
	@echo "!!! Run the 'sudo env ...' command printed above, then run: pm2 save"
	@echo ""
	@echo "==> Showing logs..."
	pm2 logs $(APP_NAME) --lines 100

.PHONY: update
update:
	@echo "==> Pulling latest changes..."
	git pull
	@echo ""
	@echo "==> Installing pnpm dependencies..."
	pnpm install --frozen-lockfile
	@echo ""
	@echo "==> Restarting pm2 server..."
	pm2 restart $(APP_NAME)
	@echo ""
	@echo "==> Showing logs..."
	pm2 logs $(APP_NAME) --lines 100

.PHONY: restart
restart:
	pm2 restart $(APP_NAME)

.PHONY: stop
stop:
	pm2 stop $(APP_NAME)

.PHONY: status
status:
	pm2 status

.PHONY: logs
logs:
	pm2 logs $(APP_NAME) --lines 100
