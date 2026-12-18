#import <UIKit/UIKit.h>
#import <Metal/Metal.h>
#import <MetalKit/MetalKit.h>
#import "ImGuiUI.h"

@interface ImGuiOverlayView : MTKView <MTKViewDelegate>
@property (nonatomic, strong) id<MTLCommandQueue> commandQueue;
@end

@implementation ImGuiOverlayView

- (instancetype)initWithFrame:(CGRect)frame device:(id<MTLDevice>)device {
    self = [super initWithFrame:frame device:device];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        self.opaque = NO;
        self.clearColor = MTLClearColorMake(0, 0, 0, 0);
        self.delegate = self;
        self.preferredFramesPerSecond = 60;
        self.userInteractionEnabled = NO;
        _commandQueue = [device newCommandQueue];
    }
    return self;
}

- (void)drawInMTKView:(MTKView *)view {
    MTLRenderPassDescriptor *renderPass = view.currentRenderPassDescriptor;
    if (!renderPass || !view.currentDrawable) return;

    ImGuiUI_NewFrame(renderPass,
                     view.bounds.size.width,
                     view.bounds.size.height,
                     view.drawableSize.width / view.bounds.size.width,
                     view.drawableSize.height / view.bounds.size.height);
    static bool showMenu = true;
    ImGuiUI_RenderMenu(&showMenu);

    id<MTLCommandBuffer> commandBuffer = [_commandQueue commandBuffer];
    id<MTLRenderCommandEncoder> encoder =
        [commandBuffer renderCommandEncoderWithDescriptor:renderPass];
    ImGuiUI_RenderDrawData(commandBuffer, encoder);
    [encoder endEncoding];
    [commandBuffer presentDrawable:view.currentDrawable];
    [commandBuffer commit];
}

- (void)mtkView:(MTKView *)view drawableSizeWillChange:(CGSize)size {}

@end

@interface ImGuiOverlayWindow : UIWindow
@property (nonatomic, strong) ImGuiOverlayView *overlayView;
@end

@implementation ImGuiOverlayWindow

- (instancetype)initWithWindowScene:(UIWindowScene *)windowScene {
    CGRect screen = windowScene.coordinateSpace.bounds;
    self = [super initWithFrame:screen];
    if (!self) return nil;

    [self setWindowScene:windowScene];
    self.backgroundColor = [UIColor clearColor];
    self.opaque = NO;
    self.windowLevel = UIWindowLevelStatusBar + 100;
    self.userInteractionEnabled = YES;
    self.rootViewController = [[UIViewController alloc] init];
    self.rootViewController.view.backgroundColor = [UIColor clearColor];
    self.rootViewController.view.opaque = NO;
    self.rootViewController.view.userInteractionEnabled = NO;
    return self;
}

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    CGRect windowRect = ImGuiUI_WindowRect();
    if (!CGRectIsEmpty(windowRect) &&
        CGRectContainsPoint(windowRect, point)) {
        return _overlayView.isHidden ? nil : self;
    }
    return nil;
}

- (BOOL)pointInside:(CGPoint)point withEvent:(UIEvent *)event {
    CGRect windowRect = ImGuiUI_WindowRect();
    return !CGRectIsEmpty(windowRect) &&
           CGRectContainsPoint(windowRect, point);
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    UITouch *touch = [touches anyObject];
    ImGuiUI_SetMouse([touch locationInView:_overlayView], true);
}

- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    UITouch *touch = [touches anyObject];
    ImGuiUI_SetMouse([touch locationInView:_overlayView], true);
}

- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    UITouch *touch = [touches anyObject];
    ImGuiUI_SetMouse([touch locationInView:_overlayView], false);
}

- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    ImGuiUI_SetMouse(CGPointZero, false);
}

@end

static ImGuiOverlayWindow *g_OverlayWindow;

static void (^g_SetupOverlay)(int);

%ctor {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        g_SetupOverlay = ^(int left) {
            UIWindowScene *scene = nil;
            for (UIScene *candidate in [UIApplication sharedApplication].connectedScenes) {
                if ([candidate isKindOfClass:[UIWindowScene class]]) {
                    scene = (UIWindowScene *)candidate;
                    if (candidate.activationState == UISceneActivationStateForegroundActive)
                        break;
                }
            }
            id<MTLDevice> device = scene ? MTLCreateSystemDefaultDevice() : nil;
            if (!scene || !device) {
                if (left > 1)
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)),
                                   dispatch_get_main_queue(), ^{ g_SetupOverlay(left - 1); });
                return;
            }

            ImGuiUI_Initialize(device);

            g_OverlayWindow = [[ImGuiOverlayWindow alloc] initWithWindowScene:scene];

            g_OverlayWindow.overlayView =
                [[ImGuiOverlayView alloc] initWithFrame:g_OverlayWindow.bounds device:device];
            g_OverlayWindow.overlayView.autoresizingMask =
                UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
            [g_OverlayWindow.rootViewController.view addSubview:g_OverlayWindow.overlayView];

            g_OverlayWindow.hidden = NO;
        };
        g_SetupOverlay(15);
    });
}
