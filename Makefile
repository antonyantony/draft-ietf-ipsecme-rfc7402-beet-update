XML_FILE ?= beet.xml

DOCNAME_FULL := $(shell xmllint --xpath "string(//rfc/@docName)" $(XML_FILE) 2>/dev/null)
DOCNAME_BASE := $(shell echo $(DOCNAME_FULL) | sed -E 's/-[0-9]+$$//')
VERSION := $(shell echo $(DOCNAME_FULL) | sed -E 's/.*-([0-9]{2})$$/\1/')

NEW_FILE := draft/$(DOCNAME_FULL)
PBASE := publish/$(DOCNAME_FULL)

MAIN_BRANCH ?= main

BRANCH_EXISTS := $(shell git rev-parse --verify $(MAIN_BRANCH) 2>/dev/null)

all: $(NEW_FILE).xml $(NEW_FILE).txt $(NEW_FILE).html

lint:
	@xmllint --format $(NEW_FILE).xml

rfcdiff:
	@rfcdiff --body --diff $(OLD_FILE).txt $(NEW_FILE).txt

.PHONY: all lint rfcdiff

$(NEW_FILE).html: $(XML_FILE)
	xml2rfc --cache /tmp --html $(NEW_FILE).xml

$(NEW_FILE).txt: $(XML_FILE)
	xml2rfc --cache /tmp --text $(NEW_FILE).xml

$(NEW_FILE).xml: $(XML_FILE)
	mkdir -p draft
	cp $(XML_FILE) $@

.PHONY: git-clean-check
git-clean-check:
	@echo Checking for git clean status
	@STATUS="$$(git status -s)"; [[ -z "$$STATUS" ]] || echo "$$STATUS"

.PHONY: main-branch-check
main-branch-check:
ifeq ($(BRANCH_EXISTS),)
	$(error Branch '$(MAIN_BRANCH)' does not exist. Exiting.)
endif

.PHONY: publish
publish: main-branch-check git-clean-check $(NEW_FILE).xml
	@mkdir -p publish
	# cp $(NEW_FILE).xml $(NEW_FILE).html $(NEW_FILE).txt publish/
	cp $(NEW_FILE).xml publish/
	git add $(PBASE).xml
	git commit -m "publish $(PBASE)"

debug:
	@echo "DOCNAME_FULL = [$(DOCNAME_FULL)]"
	@echo "DOCNAME_BASE = [$(DOCNAME_BASE)]"
	@echo "VERSION = [$(VERSION)]"
	@echo "NEW_FILE = [$(NEW_FILE)]"
