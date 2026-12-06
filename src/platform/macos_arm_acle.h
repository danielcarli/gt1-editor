// Force-included on macOS only (see gt1-core.pri).
// Qt 6.8.3's qyieldcpu.h calls __yield() on ARM without including
// <arm_acle.h>, which recent Apple Clang rejects as an implicit declaration.
// The guard keeps Intel and universal builds working: the header exists
// only for ARM targets.
#pragma once
#if defined(__aarch64__) || defined(__arm64__) || defined(__arm__)
#include <arm_acle.h>
#endif
