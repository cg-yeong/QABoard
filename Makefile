TUIST = mise exec -- tuist

# 프로젝트를 처음부터 다시 생성한다.
project:
	$(TUIST) clean
	$(TUIST) install
	$(TUIST) generate --no-open

# 단위 테스트를 모두 실행한다(CI와 같은 명령). 실행 후 Xcode용 워크스페이스를 다시 생성한다.
test:
	$(TUIST) test QABoard --skip-ui-tests --no-upload --no-selective-testing
	$(TUIST) generate --no-open

.PHONY: project test
