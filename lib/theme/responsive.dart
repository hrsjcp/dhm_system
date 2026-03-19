import 'package:flutter/material.dart';

class Responsive {
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }

  static bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.width >= 600 && MediaQuery.of(context).size.width < 1024;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1024;
  }

  static double getAppBarHeight(BuildContext context) {
    return isMobile(context) ? 56 : 64;
  }

  static EdgeInsets getPadding(BuildContext context) {
    if (isMobile(context)) {
      return const EdgeInsets.all(16);
    } else if (isTablet(context)) {
      return const EdgeInsets.all(24);
    } else {
      return const EdgeInsets.all(32);
    }
  }

  static double getCardBorderRadius(BuildContext context) {
    if (isMobile(context)) {
      return 12;
    } else if (isTablet(context)) {
      return 16;
    } else {
      return 20;
    }
  }

  static double getButtonHeight(BuildContext context) {
    if (isMobile(context)) {
      return 48;
    } else if (isTablet(context)) {
      return 52;
    } else {
      return 56;
    }
  }

  static double getFontSize(BuildContext context, double mobileSize) {
    if (isMobile(context)) {
      return mobileSize;
    } else if (isTablet(context)) {
      return mobileSize * 1.1;
    } else {
      return mobileSize * 1.2;
    }
  }

  static Widget responsiveScaffold({
    required BuildContext context,
    required Widget body,
    PreferredSizeWidget? appBar,
    Widget? floatingActionButton,
    Widget? drawer,
    Color? backgroundColor,
  }) {
    return Scaffold(
      appBar: appBar,
      body: Container(
        color: backgroundColor,
        child: body,
      ),
      floatingActionButton: floatingActionButton,
      drawer: drawer,
    );
  }

  static Widget responsiveCard({
    required BuildContext context,
    required Widget child,
    EdgeInsetsGeometry? margin,
    EdgeInsetsGeometry? padding,
    Color? color,
    BoxBorder? border,
    List<BoxShadow>? boxShadow,
    BorderRadius? borderRadius,
    VoidCallback? onTap,
  }) {
    final defaultBorderRadius = BorderRadius.circular(getCardBorderRadius(context));
    
    return Card(
      margin: margin ?? EdgeInsets.symmetric(
        horizontal: isMobile(context) ? 16 : 24,
        vertical: isMobile(context) ? 8 : 12,
      ),
      elevation: 0,
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ?? defaultBorderRadius,
        side: border as BorderSide? ?? BorderSide(color: Colors.transparent),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius ?? defaultBorderRadius,
        child: Padding(
          padding: padding ?? EdgeInsets.all(isMobile(context) ? 16 : 20),
          child: child,
        ),
      ),
    );
  }

  static Widget responsiveButton({
    required BuildContext context,
    required String text,
    required VoidCallback onPressed,
    Color? color,
    Color? textColor,
    double? width,
    EdgeInsetsGeometry? padding,
    BorderRadius? borderRadius,
    bool isLoading = false,
  }) {
    return SizedBox(
      width: width,
      height: getButtonHeight(context),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius ?? BorderRadius.circular(getCardBorderRadius(context)),
          ),
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: padding ?? EdgeInsets.symmetric(
            horizontal: isMobile(context) ? 20 : 24,
            vertical: isMobile(context) ? 12 : 14,
          ),
        ),
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
                text,
                style: TextStyle(
                  fontSize: getFontSize(context, 16),
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  static Widget responsiveTextField({
    required BuildContext context,
    required String labelText,
    String? hintText,
    IconData? prefixIcon,
    IconData? suffixIcon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
    void Function(String)? onSubmitted,
    TextEditingController? controller,
    int? maxLength,
    int? maxLines = 1,
    bool enabled = true,
    String? initialValue,
  }) {
    return TextFormField(
      controller: controller,
      initialValue: initialValue,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        labelStyle: TextStyle(
          fontSize: getFontSize(context, 14),
        ),
        hintStyle: TextStyle(
          fontSize: getFontSize(context, 14),
          color: Colors.grey[400],
        ),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: Colors.grey[600])
            : null,
        suffixIcon: suffixIcon != null || obscureText
            ? IconButton(
                icon: Icon(
                  obscureText
                      ? (obscureText ? Icons.visibility_off : Icons.visibility)
                      : suffixIcon,
                  color: Colors.grey[600],
                ),
                onPressed: obscureText ? null : () {},
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(getCardBorderRadius(context)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(getCardBorderRadius(context)),
          borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(getCardBorderRadius(context)),
          borderSide: BorderSide(color: Colors.blue[600]!, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: isMobile(context) ? 16 : 20,
          vertical: isMobile(context) ? 14 : 16,
        ),
        counterText: '',
      ),
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLength: maxLength,
      maxLines: maxLines,
      enabled: enabled,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      style: TextStyle(
        fontSize: getFontSize(context, 16),
      ),
    );
  }

  static Widget responsiveGrid({
    required BuildContext context,
    required List<Widget> children,
    int? crossAxisCount,
    double? crossAxisSpacing,
    double? mainAxisSpacing,
    double? childAspectRatio,
  }) {
    final defaultCrossAxisCount = isMobile(context) ? 1 : isTablet(context) ? 2 : 3;
    final defaultCrossAxisSpacing = isMobile(context) ? 16.0 : isTablet(context) ? 20.0 : 24.0;
    final defaultMainAxisSpacing = isMobile(context) ? 16.0 : isTablet(context) ? 20.0 : 24.0;
    final defaultChildAspectRatio = isMobile(context) ? 1.0 : isTablet(context) ? 1.2 : 1.5;

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount ?? defaultCrossAxisCount,
      crossAxisSpacing: crossAxisSpacing ?? defaultCrossAxisSpacing,
      mainAxisSpacing: mainAxisSpacing ?? defaultMainAxisSpacing,
      childAspectRatio: childAspectRatio ?? defaultChildAspectRatio,
      children: children,
    );
  }

  static EdgeInsets getResponsivePadding(BuildContext context) {
    if (isMobile(context)) {
      return const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    } else if (isTablet(context)) {
      return const EdgeInsets.symmetric(horizontal: 24, vertical: 16);
    } else {
      return const EdgeInsets.symmetric(horizontal: 32, vertical: 20);
    }
  }

  static EdgeInsets getResponsiveMargin(BuildContext context) {
    if (isMobile(context)) {
      return const EdgeInsets.symmetric(horizontal: 16, vertical: 8);
    } else if (isTablet(context)) {
      return const EdgeInsets.symmetric(horizontal: 24, vertical: 12);
    } else {
      return const EdgeInsets.symmetric(horizontal: 32, vertical: 16);
    }
  }
}