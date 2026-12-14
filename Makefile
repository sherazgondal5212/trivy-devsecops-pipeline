IMAGE ?= trivy-demo
.PHONY: build scan build-vuln scan-vuln test

test:
	cd app && pip install -r requirements.txt pytest -q && python -m pytest -q

build:
	docker build -t $(IMAGE):secure -f Dockerfile .

scan: build
	trivy image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 $(IMAGE):secure

build-vuln:
	docker build -t $(IMAGE):vulnerable -f Dockerfile.vulnerable .

scan-vuln: build-vuln
	trivy image --severity HIGH,CRITICAL --exit-code 1 $(IMAGE):vulnerable
