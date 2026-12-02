.DEFAULT_GOAL := help
.PHONY: help test build package check

CLIPIMGINFO_OUTPUT_DIR ?= .build

help:
	@printf '%s\n' 'make test     Run the Swift tests on macOS' \
		'make build    Build and verify the signed local app' \
		'make package  Build the app and verify its versioned ZIP' \
		'make check    Run the tests and package checks'

test:
	swift test

build:
	./Scripts/build-app.sh "$(CLIPIMGINFO_OUTPUT_DIR)"

package:
	./Scripts/package-app.sh "$(CLIPIMGINFO_OUTPUT_DIR)"

check: test
	$(MAKE) package
