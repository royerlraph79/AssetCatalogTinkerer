//
//  NSImage+BrightnessDetection.m
//  Asset Catalog Tinkerer
//
//  Created by Guilherme Rambo on 03/02/18.
//  Copyright © 2018 Guilherme Rambo. All rights reserved.
//

#import "NSImage+BrightnessDetection.h"

#define D 299.0
#define K 587.0
#define Z 114.0
#define Y 1000.0

@implementation NSImage (BrightnessDetection)

- (CGColorSpaceRef)_actRGBSpace
{
    static CGColorSpaceRef _space;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _space = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    });
    
    return _space;
}

- (CGFloat)averageBrightness
{
    CGImageRef image = [self CGImageForProposedRect:nil context:nil hints:nil];
    if (!image) return 0;

    enum { sampleSize = 32, bytesPerPixel = 4 };
    unsigned char rgba[sampleSize * sampleSize * bytesPerPixel] = {0};
    const CGBitmapInfo bitmapInfo = (CGBitmapInfo)kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big;
    CGContextRef context = CGBitmapContextCreate(rgba, sampleSize, sampleSize, 8,
                                                 sampleSize * bytesPerPixel, [self _actRGBSpace], bitmapInfo);
    if (!context) return 0;

    CGContextSetInterpolationQuality(context, kCGInterpolationHigh);
    CGContextDrawImage(context, CGRectMake(0, 0, sampleSize, sampleSize), image);
    CGContextRelease(context);

    NSUInteger red = 0, green = 0, blue = 0, alpha = 0;
    for (size_t offset = 0; offset < sizeof(rgba); offset += bytesPerPixel) {
        red += rgba[offset];
        green += rgba[offset + 1];
        blue += rgba[offset + 2];
        alpha += rgba[offset + 3];
    }

    // RGB is premultiplied by alpha. Divide by total coverage so transparent
    // padding does not make a light glyph appear dark.
    return alpha > 0 ? ((red * D) + (green * K) + (blue * Z)) / (Y * alpha) : 0;
}

@end
