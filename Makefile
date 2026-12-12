PLAYDATE_SDK_PATH ?= /opt/playdate-sdk

Kurbelfahrplan.pdx: source/schedule.json
	$(PLAYDATE_SDK_PATH)/bin/pdc source $@

Kurbelfahrplan.pdx.zip: Kurbelfahrplan.pdx
	zip -r $@ Kurbelfahrplan.pdx

docs:
	rm -rf /tmp/kurbelfahrplan-docs
	mkdir -p /tmp/kurbelfahrplan-docs
	git init -q /tmp/kurbelfahrplan-docs
	git filter-repo --subdirectory-filter site --target /tmp/kurbelfahrplan-docs
	cd /tmp/kurbelfahrplan-docs && git remote add origin git@github.com:captn3m0/kurbelfahrplan.git && git push --force origin main:gh-pages

clean:
	rm -rf Kurbelfahrplan.pdx*

# Generate schedule, abstracts and QR codes from the 40c3 hub API (needs qrencode)
source/schedule.json:
	uv run scripts/fetch_schedule.py

.PHONY: clean