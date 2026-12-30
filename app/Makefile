APP := build/Langur.app

.PHONY: build run stop test clean

build:
	swift build -c release
	mkdir -p $(APP)/Contents/MacOS
	cp Resources/Info.plist $(APP)/Contents/Info.plist
	rm -rf $(APP)/Contents/Resources
	mkdir -p $(APP)/Contents/Resources
	cp -R Resources/Characters Resources/Localization/*.lproj $(APP)/Contents/Resources/
	cp .build/release/Langur $(APP)/Contents/MacOS/Langur
	codesign --force --sign - $(APP)

run: build stop
	open $(APP)

stop:
	@pkill -x Langur || true

test:
	swift test

clean:
	rm -rf .build build
