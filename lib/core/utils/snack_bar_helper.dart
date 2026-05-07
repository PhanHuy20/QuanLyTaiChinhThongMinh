import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SnackBarHelper {
  static OverlayEntry? _overlayEntry;
  static GlobalKey<NavigatorState>? _navigatorKey;
  static bool _isInitialized = false;

  static void initialize(GlobalKey<NavigatorState> navigatorKey) {
    _navigatorKey = navigatorKey;
    _isInitialized = true;
  }

  static BuildContext? get _context {
    if (!_isInitialized || _navigatorKey?.currentContext == null) {
      return null;
    }
    return _navigatorKey!.currentContext;
  }

  static OverlayState? get _overlay {
    final context = _context;
    if (context == null) return null;

    final navigator = Navigator.of(context);
    if (navigator.overlay != null) {
      return navigator.overlay;
    }

    return Overlay.of(context);
  }

  static Future<void> showMessage(
    String? message, {
    String? title,
    Duration? duration,
  }) async {
    if (message == null) return;

    final context = _context;
    if (context == null || !_isInitialized) {
      return;
    }

    _removeOverlay();
    _overlayEntry = _createOverlayEntry(
      message: message,
      title: title,
      backgroundColor: const Color(0xFF2E7D32),
      shadowColor: const Color(0xFF1B5E20),
      textColor: Colors.white,
      iconColor: Colors.white,
      duration: duration ?? const Duration(seconds: 2),
      isSuccess: true,
    );

    final overlay = _overlay;
    if (overlay != null && _overlayEntry != null) {
      try {
        overlay.insert(_overlayEntry!);
        _autoRemoveOverlay(duration ?? const Duration(seconds: 2));
      } catch (e) {
        _overlayEntry = null;
      }
    } else {
      _overlayEntry = null;
    }
  }

  static Future<void> showError(
    String? message, {
    Duration? duration,
    String? title,
  }) async {
    if (message == null) return;

    final context = _context;
    if (context == null || !_isInitialized) {
      return;
    }

    _removeOverlay();
    _overlayEntry = _createOverlayEntry(
      message: message,
      title: title,
      backgroundColor: const Color(0xFF72232E),
      shadowColor: const Color(0xFF5A1B24),
      textColor: Colors.white,
      iconColor: Colors.white,
      duration: duration ?? const Duration(seconds: 2),
      isSuccess: false,
    );

    final overlay = _overlay;
    if (overlay != null && _overlayEntry != null) {
      try {
        overlay.insert(_overlayEntry!);
        _autoRemoveOverlay(duration ?? const Duration(seconds: 2));
      } catch (e) {
        _overlayEntry = null;
      }
    } else {
      _overlayEntry = null;
    }
  }

  static OverlayEntry _createOverlayEntry({
    required String message,
    String? title,
    required Color backgroundColor,
    required Color shadowColor,
    required Color textColor,
    required Color iconColor,
    required Duration duration,
    required bool isSuccess,
  }) {
    return OverlayEntry(
      builder: (context) {
        final isDarkMode = Theme.of(context).brightness == Brightness.dark;

        return Positioned(
          top: MediaQuery.of(context).padding.top + 50.h,
          left: 20.w,
          right: 20.w,
          child: Material(
            color: Colors.transparent,
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 300),
              tween: Tween(begin: 0.0, end: 1.0),
              builder: (context, value, child) {
                return Transform.translate(
                  offset: Offset(0, -50 * (1 - value)),
                  child: Opacity(
                    opacity: value,
                    child: Stack(
                      children: [
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 8.w),
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 16.h,
                          ),
                          decoration: BoxDecoration(
                            color: backgroundColor,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (title != null)
                                      Padding(
                                        padding: EdgeInsets.only(bottom: 4.h),
                                        child: Text(
                                          title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                color: textColor,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 14.sp,
                                              ),
                                        ),
                                      ),
                                    Text(
                                      message,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: textColor.withValues(
                                              alpha: 0.95,
                                            ),
                                            fontWeight: FontWeight.w500,
                                            fontSize: 13.sp,
                                            height: 1.3,
                                          ),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 8.w),
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: _removeOverlay,
                                child: Container(
                                  width: 32.w,
                                  height: 32.h,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.close_rounded,
                                    color: iconColor.withValues(alpha: 0.8),
                                    size: 18.sp,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          bottom: 4.h,
                          child: Container(
                            margin: EdgeInsets.symmetric(horizontal: 8.w),
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 13.h,
                            ),
                            decoration: BoxDecoration(
                              color: isDarkMode
                                  ? (isSuccess
                                        ? const Color(0xff1A2E1D)
                                        : const Color(0xff2E1A1D))
                                  : (isSuccess
                                        ? const Color(0xffD4F4DD)
                                        : const Color(0xffFFCDD2)),
                              borderRadius: BorderRadius.circular(16.r),
                              boxShadow: [
                                BoxShadow(
                                  color: shadowColor.withValues(alpha: 0.3),
                                  offset: const Offset(0, 4),
                                  blurRadius: 12,
                                  spreadRadius: 0,
                                ),
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  offset: const Offset(0, 2),
                                  blurRadius: 8,
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (title != null)
                                        Padding(
                                          padding: EdgeInsets.only(bottom: 4.h),
                                          child: Text(
                                            title,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall
                                                ?.copyWith(
                                                  color: isDarkMode
                                                      ? (isSuccess
                                                            ? const Color(
                                                                0xff7BC67C,
                                                              )
                                                            : const Color(
                                                                0xffF08080,
                                                              ))
                                                      : (isSuccess
                                                            ? const Color(
                                                                0xff2D5016,
                                                              )
                                                            : const Color(
                                                                0xff8B0000,
                                                              )),
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 14.sp,
                                                ),
                                          ),
                                        ),
                                      Text(
                                        message,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: isDarkMode
                                                  ? (isSuccess
                                                        ? const Color(
                                                            0xff7BC67C,
                                                          )
                                                        : const Color(
                                                            0xffF08080,
                                                          ))
                                                  : (isSuccess
                                                        ? const Color(
                                                            0xff2D5016,
                                                          )
                                                        : const Color(
                                                            0xff8B0000,
                                                          )),
                                              fontWeight: FontWeight.w500,
                                              fontSize: 13.sp,
                                              height: 1.3,
                                            ),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: _removeOverlay,
                                  child: Container(
                                    width: 32.w,
                                    height: 32.h,
                                    decoration: BoxDecoration(
                                      color: isDarkMode
                                          ? (isSuccess
                                                ? const Color(0xff7BC67C)
                                                : const Color(0xffF08080))
                                          : (isSuccess
                                                    ? const Color(0xff2D5016)
                                                    : const Color(0xff8B0000))
                                                .withValues(alpha: 0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.close_rounded,
                                      color: Colors.white,
                                      size: 18.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  static void _autoRemoveOverlay(Duration duration) {
    Future.delayed(duration, () {
      if (_context != null && _overlayEntry != null) {
        _removeOverlayWithAnimation();
      }
    });
  }

  static void _removeOverlayWithAnimation() {
    final overlay = _overlayEntry;
    if (overlay != null && overlay.mounted) {
      try {
        overlay.markNeedsBuild();
      } catch (e) {
        _removeOverlay();
        return;
      }

      Future.delayed(const Duration(milliseconds: 200), () {
        try {
          if (overlay.mounted) {
            overlay.remove();
          }
        } catch (e) {
          debugPrint('Error removing overlay with animation: $e');
        } finally {
          _overlayEntry = null;
        }
      });
    } else {
      _overlayEntry = null;
    }
  }

  static void _removeOverlay() {
    final overlay = _overlayEntry;
    if (overlay != null) {
      try {
        if (overlay.mounted) {
          overlay.remove();
        }
      } catch (e) {
        debugPrint('Overlay already removed or disposed');
      } finally {
        _overlayEntry = null;
      }
    }
  }

  static bool get isInitialized => _isInitialized;

  static bool get hasContext => _context != null;

  static void dispose() {
    _removeOverlay();
    _navigatorKey = null;
    _isInitialized = false;
  }
}
