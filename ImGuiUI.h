#pragma once

#import <CoreGraphics/CoreGraphics.h>
#import <Metal/Metal.h>

void ImGuiUI_Initialize(id<MTLDevice> device);
void ImGuiUI_NewFrame(MTLRenderPassDescriptor *renderPass,
                      CGFloat width,
                      CGFloat height,
                      CGFloat framebufferScaleX,
                      CGFloat framebufferScaleY);
void ImGuiUI_RenderMenu(bool *showMenu);
void ImGuiUI_RenderDrawData(id<MTLCommandBuffer> commandBuffer,
                            id<MTLRenderCommandEncoder> commandEncoder);
void ImGuiUI_SetMouse(CGPoint position, bool down);
CGRect ImGuiUI_WindowRect(void);
