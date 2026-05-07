import 'package:flutter/material.dart';
import 'package:government_handling/customes/styles.dart';
import 'package:government_handling/util/color_constant.dart';

class OverviewCard extends StatelessWidget {
  final String title;
  final String conts;
  final IconData icon;
  final double progress;
  final Color cardColor;
  final int index;
  final String totalComplaints;
  final VoidCallback? onTap;

  const OverviewCard({
    super.key,
    required this.title,
    required this.conts,
    required this.icon,
    required this.progress,
    required this.cardColor,
    required this.index,
    required this.totalComplaints,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        // padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: cardColor.withValues(alpha: 0.12),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(25),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Icon
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cardColor.withAlpha(30), // ✅ same circle bg
                // shape: BoxShape.circle,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: cardColor, size: 28),
            ),

            const SizedBox(height: 12),

            /// Title
            Text(
              title,
              style: Styles.textStyleExtraSmall(context, color: cardColor),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              textScaler: const TextScaler.linear(1),
            ),

            const SizedBox(height: 8),

            /// Count
            Text(
              conts,
              style: Styles.textStyleExtraLarge(context, color: cardColor),
              textScaler: const TextScaler.linear(1),
            ),

            const SizedBox(height: 12),

            /// Progress Bar
            Flexible(
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                backgroundColor: Colors.grey.shade200, // ✅ same bg
                valueColor: AlwaysStoppedAnimation<Color>(cardColor),
                minHeight: 5,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const SizedBox(height: 5),

            /// Footer
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                "$totalComplaints/$conts",
                style: Styles.textStyleExtraSmall(
                  context,
                  color: AppColor.hintTextColor,
                ).copyWith(fontSize: 9.5),
                textScaler: const TextScaler.linear(1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
