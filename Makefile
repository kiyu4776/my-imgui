THEOS_PACKAGE_SCHEME = rootless
TARGET = iphone:clang:latest:15.0
ARCHS = arm64 arm64e
PACKAGE_VERSION = $(THEOS_PACKAGE_BASE_VERSION)


include $(THEOS)/makefiles/common.mk

TWEAK_NAME = ImGui

$(TWEAK_NAME)_FILES = config.xm \
	imgui.mm \
	imgui/imgui.cpp \
	imgui/imgui_draw.cpp \
	imgui/imgui_tables.cpp \
	imgui/imgui_widgets.cpp \
	imgui/backends/imgui_impl_metal.mm


$(TWEAK_NAME)_CFLAGS =  -Wno-error=unused-variable -Wno-vla-extension -fobjc-arc -I. -I./imgui -std=c++17 -fno-exceptions -fno-rtti \
	-fvisibility=hidden -fvisibility-inlines-hidden \
	-Os \
	-DNDEBUG
$(TWEAK_NAME)_FRAMEWORKS = UIKit Metal MetalKit

include $(THEOS_MAKE_PATH)/tweak.mk
