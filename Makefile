TUIST = mise exec -- tuist

project:
	$(TUIST) clean
	$(TUIST) install
	$(TUIST) generate --no-open

test:
	$(TUIST) test QABoard --skip-ui-tests

.PHONY: project test
