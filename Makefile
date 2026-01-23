PLAYDATE_SDK_PATH ?= /opt/playdate-sdk

Kurbelfahrplan.pdx: source/schedule.json source/abstracts.json source/qr
	$(PLAYDATE_SDK_PATH)/bin/pdc source $@

Kurbelfahrplan.pdx.zip: Kurbelfahrplan.pdx
	zip -r $@ Kurbelfahrplan.pdx

clean:
	rm -rf Kurbelfahrplan.pdx

# Generate schedule from FOSDEM ICS
source/schedule.json:
	python3 scripts/fetch_schedule.py

# Generate abstracts from sojourner JSON
source/abstracts.json:
	uv run scripts/abstracts.py

.PHONY: clean