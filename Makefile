FLUTTER ?= flutter

.PHONY: test test-all test-integration

test: test-all

test-all:
	@set -eu; \
	$(FLUTTER) test; \
	for test_dir in $$(find packages -type f -path '*/test/*_test.dart' -size +0c -exec dirname {} \; | sort -u); do \
		echo "==> Running tests in $$test_dir/.."; \
		(cd "$$test_dir/.." && $(FLUTTER) test); \
	done

# Needs a booted simulator or a connected device.
test-integration:
	$(FLUTTER) test integration_test
