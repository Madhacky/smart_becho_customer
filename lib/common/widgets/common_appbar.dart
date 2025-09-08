import 'package:flutter/material.dart';
import 'package:get/get.dart';

Widget buildCustomAppBar(
  String title, {
  required bool isdark,
  Widget? actionItem,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color:
                  isdark
                      ? Colors.black.withValues(alpha: 0.3)
                      : Colors.white.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_rounded,
              color: isdark ? Colors.black : Colors.white,
              size: 20,
            ),
            onPressed: () => Get.back(),
            padding: const EdgeInsets.all(8),
          ),
        ),
        const Spacer(),
        Text(
          title,
          style: TextStyle(
            color: isdark ? Colors.black : Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        Spacer(),
        actionItem ?? SizedBox.shrink(),
      ],
    ),
  );
}

SliverAppBar buildStyledSliverAppBar({
  required String title,
  required bool isDark,
  List<Widget>? action,
  bool? isDrawer = false,
}) {
  return SliverAppBar(
    expandedHeight: 80.0,
    floating: true,
    pinned: true,
    snap: false,
    backgroundColor: isDark ? Colors.black : Colors.grey[50],
    elevation: 0,
    automaticallyImplyLeading: isDrawer == true, // This will show hamburger menu
    
    // ✅ Correct leading widget for drawer
    leading: isDrawer == true 
        ? Builder(
            builder: (context) => Padding(
              padding: const EdgeInsets.only(left: 12.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: !isDark
                        ? Colors.black.withValues(alpha: 0.3)
                        : Colors.white.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.menu_rounded, // Use menu icon for drawer
                    color: !isDark ? Colors.black : Colors.white,
                    size: 22,
                  ),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  padding: const EdgeInsets.all(8),
                ),
              ),
            ),
          )
        : Padding(
            padding: const EdgeInsets.only(left: 12.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: !isDark
                      ? Colors.black.withValues(alpha: 0.3)
                      : Colors.white.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: IconButton(
                icon: Icon(
                  Icons.arrow_back_ios_rounded,
                  color: !isDark ? Colors.black : Colors.white,
                  size: 22,
                ),
                onPressed: () => Get.back(),
                padding: const EdgeInsets.all(8),
              ),
            ),
          ),
    
    actions: action,
    centerTitle: true,
    title: Padding(
      padding: const EdgeInsets.only(left: 12.0),
      child: Text(
        title,
        style: TextStyle(
          color: isDark ? Colors.black : Colors.black87,
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}