.PHONY: up down clear reset init

CURRENT_DIR := $(PWD)
IMAGE_NAME := elastic-image
CONTAINER_NAME:= elasticsearch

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
	docker logs --tail 150 $(CONTAINER_NAME)