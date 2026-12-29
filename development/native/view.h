/* Adapted from the MIT-licensed OpenIHU Display Sample, by aaayd.
 * Sensus Blocks: HMI lifecycle only; no DIM, radio, CAN or firmware access. */
#pragma once
#include <ihu/ihu.h>
#include "qt_min.h"
inline void *operator new(unsigned int, void *p) { return p; }
extern const QMetaObject *const qobject_meta_import __asm__("__imp_?staticMetaObject@QObject@@2UQMetaObject@@B");
extern wchar_t g_base[260];
class Shell;
Shell *shell_start(QQuickView *view);
bool shell_qml_loaded(Shell *shell);
