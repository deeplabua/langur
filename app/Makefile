APP := build/Langur.app

# Flags and clothes are private; a build from the public code has none.
WARDROBE ?= ../merch

.PHONY: build run stop test clean

build:
	swift build -c release
	mkdir -p $(APP)/Contents/MacOS
	cp Resources/Info.plist $(APP)/Contents/Info.plist
	rm -rf $(APP)/Contents/Resources
	mkdir -p $(APP)/Contents/Resources
	cp -R Resources/Localization/*.lproj Resources/AppIcon.icns $(APP)/Contents/Resources/
	if [ -d "$(WARDROBE)" ]; then mkdir $(APP)/Contents/Resources/Wardrobe && cp -R $(WARDROBE)/clothes $(WARDROBE)/flags $(APP)/Contents/Resources/Wardrobe/; fi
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
