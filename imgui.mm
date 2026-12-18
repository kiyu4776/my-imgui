#import "ImGuiUI.h"
#import "imgui/imgui.h"
#import "imgui/imgui_internal.h"
#import "imgui/backends/imgui_impl_metal.h"


static bool g_MouseDown = false;
static CGPoint g_MousePos = CGPointZero;
static CGRect g_ImGuiWindowRect = CGRectZero;

void ImGuiUI_Initialize(id<MTLDevice> device) {
    ImGui::CreateContext();
    ImGui_ImplMetal_Init(device);
}

void ImGuiUI_NewFrame(MTLRenderPassDescriptor *renderPass,
                      CGFloat width,
                      CGFloat height,
                      CGFloat framebufferScaleX,
                      CGFloat framebufferScaleY) {
    ImGuiIO &io = ImGui::GetIO();
    io.MousePos = ImVec2(g_MousePos.x, g_MousePos.y);
    io.MouseDown[0] = g_MouseDown;
    io.DisplaySize = ImVec2(width, height);
    io.DisplayFramebufferScale =
        ImVec2(framebufferScaleX, framebufferScaleY);
    io.DeltaTime = 1.0f / 60.0f;

    ImGui_ImplMetal_NewFrame(renderPass);
    ImGui::NewFrame();
}

void ImGuiUI_RenderMenu(bool *showMenu) { // 画面に出すやつ
    static bool isButtonPressed = false;
    static bool testCheckbox = false;
    static int testRadio = 0;
    static float testSliderFloat = 0.5f;
    static int testSliderInt = 50;
    static float testDragFloat = 0.0f;
    static int testCombo = 0;
    static const char *comboItems[] = {"Item 0", "Item 1", "Item 2"};
    if (!showMenu || !*showMenu) return;
    ImGui::Begin("Dear ImGui");
    ImGui::TextUnformatted("Hello from ImGui");
    if (ImGui::Button("Press Me")) {
        isButtonPressed = !isButtonPressed;
    }
    ImGui::TextUnformatted(isButtonPressed ? "Button: true" : "Button: false");
    ImGui::Separator();
    ImGui::Checkbox("Checkbox", &testCheckbox);
    ImGui::RadioButton("Radio A", &testRadio, 0);
    ImGui::SameLine();
    ImGui::RadioButton("Radio B", &testRadio, 1);
    ImGui::SliderFloat("Slider Float", &testSliderFloat, 0.0f, 1.0f, "%.2f");
    ImGui::SliderInt("Slider Int", &testSliderInt, 0, 100);
    ImGui::DragFloat("Drag Float", &testDragFloat, 0.01f, 0.0f, 1.0f, "%.2f");
    ImGui::ProgressBar(testSliderFloat);
    ImGui::Combo("Combo", &testCombo, comboItems, IM_ARRAYSIZE(comboItems));
    ImGui::End();

    ImGuiContext *context = ImGui::GetCurrentContext();
    if (context) {
        for (ImGuiWindow *window : context->Windows) {
            if (window && window->Name &&
                strcmp(window->Name, "Dear ImGui") == 0) {
                g_ImGuiWindowRect = CGRectMake(
                    window->Pos.x, window->Pos.y,
                    window->Size.x, window->Size.y
                );
                break;
            }
        }
    }

    ImGui::Render();
}

void ImGuiUI_RenderDrawData(id<MTLCommandBuffer> commandBuffer,
                            id<MTLRenderCommandEncoder> commandEncoder) {
    ImGui_ImplMetal_RenderDrawData(
        ImGui::GetDrawData(), commandBuffer, commandEncoder
    );
}

void ImGuiUI_SetMouse(CGPoint position, bool down) {
    g_MousePos = position;
    g_MouseDown = down;
}

CGRect ImGuiUI_WindowRect(void) {
    return g_ImGuiWindowRect;
}
