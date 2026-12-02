.PHONY: up down clear reset init

CURRENT_DIR := $(PWD)
CONTAINER_NAME_CLIENT := elasticsearch-app-1
CONTAINER_NAME_UI := elasticsearch-kibana-1

up:
	docker compose up -d --build

down:
	docker compose down

clear:
	docker compose down -v

reset:
	docker compose down -v
	docker compose up -d --build

init:
	docker run --rm -it -v $(PWD):/app -w /app ghcr.io/astral-sh/uv:python3.12-trixie-slim uv lock

logs:
	docker logs --tail 150 $(CONTAINER_NAME_CLIENT)
	docker logs --tail 150 $(CONTAINER_NAME_UI)