.DEFAULT_GOAL := help
APP_ID := nextcloud_python_test
REPO_NAME := nextcloud-python-test
GITHUB_USER := Kheav-Kienghok
APP_NAME := Nextcloud Python Test App
APP_VERSION := 1.0.0
JSON_INFO := "{\"id\":\"$(APP_ID)\",\"name\":\"$(APP_NAME)\",\"daemon_config_name\":\"manual_install\",\"version\":\"$(APP_VERSION)\",\"secret\":\"12345\",\"port\":9030}"
.PHONY: help
help:
	@echo "  Welcome to $(APP_NAME) $(APP_VERSION)!"
	@echo ""
	@echo "  Please use \`make <target>\` where <target> is one of"
	@echo ""
	@echo "  build-push        builds CPU images and uploads them to GHCR"
	@echo ""
	@echo "  > Next commands are only for the dev environment with nextcloud-docker-dev!"
	@echo "  > They must be run from the host you are developing on, not in a Nextcloud container!"
	@echo ""
	@echo "  run30             installs $(APP_NAME) for Nextcloud 30"
	@echo "  run31             installs $(APP_NAME) for Nextcloud 31"
	@echo "  run               installs $(APP_NAME) for the latest Nextcloud"
	@echo ""
	@echo "  register30        registers the running app in Nextcloud 30"
	@echo "  register31        registers the running app in Nextcloud 31"
	@echo "  register          registers the running app in the latest Nextcloud"
.PHONY: build-push
build-push:
	# Local single-arch build for quick dev testing.
	# Multi-arch release builds are handled by .github/workflows/build-push.yml on tag push.
	# docker login ghcr.io
	DOCKER_BUILDKIT=1 docker buildx build --push \
		--tag ghcr.io/kheav-kienghok/nextcloud-python-test:latest .
.PHONY: run30
run30:
	docker exec master-stable30-1 sudo -u www-data php occ app_api:app:unregister $(APP_ID) --silent --force || true
	docker exec master-stable30-1 sudo -u www-data php occ app_api:app:register $(APP_ID) \
		--info-xml https://raw.githubusercontent.com/$(GITHUB_USER)/$(REPO_NAME)/main/appinfo/info.xml
.PHONY: run31
run31:
	docker exec master-stable31-1 sudo -u www-data php occ app_api:app:unregister $(APP_ID) --silent --force || true
	docker exec master-stable31-1 sudo -u www-data php occ app_api:app:register $(APP_ID) \
		--info-xml https://raw.githubusercontent.com/$(GITHUB_USER)/$(REPO_NAME)/main/appinfo/info.xml
.PHONY: run
run:
	docker exec master-nextcloud-1 sudo -u www-data php occ app_api:app:unregister $(APP_ID) --silent --force || true
	docker exec master-nextcloud-1 sudo -u www-data php occ app_api:app:register $(APP_ID) \
		--info-xml https://raw.githubusercontent.com/$(GITHUB_USER)/$(REPO_NAME)/main/appinfo/info.xml
.PHONY: register30
register30:
	docker exec master-stable30-1 sudo -u www-data php occ app_api:app:unregister $(APP_ID) --silent --force || true
	docker exec master-stable30-1 sudo -u www-data php occ app_api:app:register $(APP_ID) manual_install \
		--json-info $(JSON_INFO) --wait-finish
.PHONY: register31
register31:
	docker exec master-stable31-1 sudo -u www-data php occ app_api:app:unregister $(APP_ID) --silent --force || true
	docker exec master-stable31-1 sudo -u www-data php occ app_api:app:register $(APP_ID) manual_install \
		--json-info $(JSON_INFO) --wait-finish
.PHONY: register
register:
	docker exec master-nextcloud-1 sudo -u www-data php occ app_api:app:unregister $(APP_ID) --silent --force || true
	docker exec master-nextcloud-1 sudo -u www-data php occ app_api:app:register $(APP_ID) manual_install \
		--json-info $(JSON_INFO) --wait-finish
