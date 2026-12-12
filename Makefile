PLAYDATE_SDK_PATH ?= /opt/playdate-sdk

Kurbelfahrplan.pdx: source/schedule.json
	$(PLAYDATE_SDK_PATH)/bin/pdc source $@

Kurbelfahrplan.pdx.zip: Kurbelfahrplan.pdx
	zip -r $@ Kurbelfahrplan.pdx

DOCS_DIR ?= /tmp/kurbelfahrplan-docs
DOCS_REMOTE ?= git@github.com:captn3m0/kurbelfahrplan.git

# Publish site/ as a new commit on gh-pages, keeping its history
docs:
	rm -rf $(DOCS_DIR)
	git clone -q --branch gh-pages --single-branch $(DOCS_REMOTE) $(DOCS_DIR)
	rsync -a --delete --exclude .git site/ $(DOCS_DIR)/
	cd $(DOCS_DIR) && git add -A && \
		if git diff --cached --quiet; then echo "Website already up to date"; \
		else git commit -q -m "[site] Publish from $$(git -C $(CURDIR) rev-parse --short HEAD)" && git push origin gh-pages; fi

clean:
	rm -rf Kurbelfahrplan.pdx*

# Generate schedule, abstracts and QR codes from the 40c3 hub API (needs qrencode)
source/schedule.json:
	uv run scripts/fetch_schedule.py

.PHONY: clean docs