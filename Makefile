.PHONY: setup test analyze build-apk build-ios clean codegen watch all

setup:
	flutter pub get
	dart run build_runner build --delete-conflicting-outputs

test:
	flutter test --coverage

analyze:
	flutter analyze
	dart format --set-exit-if-changed .

build-apk:
	flutter build apk --release

build-ios:
	flutter build ios --release --no-codesign

clean:
	flutter clean
	rm -rf .dart_tool

codegen:
	dart run build_runner build --delete-conflicting-outputs

watch:
	dart run build_runner watch --delete-conflicting-outputs

all: analyze test build-apk
