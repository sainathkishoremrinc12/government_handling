import 'package:flutter/material.dart';
import 'package:government_handling/customes/styles.dart';
import 'package:government_handling/model/complaint_model/complaint_tickect_model.dart';
import 'package:government_handling/route_genarator.dart';
import 'package:government_handling/util/color_constant.dart';
import 'package:intl/intl.dart';

class TicketCardDesign extends StatelessWidget {
  final ComplaintTicketModel ticket;
  const TicketCardDesign({super.key, required this.ticket});

  String formatDate(String rawDateTime) {
    final dt = DateTime.tryParse(rawDateTime);
    if (dt == null) return '';
    return DateFormat('EEEE, MMMM d, y').format(dt);
  }

  String formatTime(String rawDateTime) {
    final dt = DateTime.tryParse(rawDateTime);
    if (dt == null) return '';
    return DateFormat('hh:mm a').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        AppRouteName.myTickectPage.push(context, args: ticket);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColor.mainTextColor.withAlpha(20),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                ticket.status,
                style: Styles.textStyleSmall(
                  context,
                  color: AppColor.mainTextColor,
                  
                ),
                textScaler: TextScaler.linear(1),
              ),
            ),
            SizedBox(height: 10),

            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.white,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Icon(Icons.person, color: AppColor.hintTextColor),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    ticket.username,
                    style: Styles.textStyleMedium(context),
                    textScaler: TextScaler.linear(1),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  "View",
                  style: Styles.textStyleSmall(
                    context,
                    color: AppColor.mainTextColor,
                  ),
                  textScaler: TextScaler.linear(1),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 8),
                Text(
                  formatDate(ticket.dateTime),
                  style: Styles.textStyleSmall(
                    context,
                    color: AppColor.hintTextColor,
                  ),
                  textScaler: TextScaler.linear(1),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                Icon(
                  Icons.access_time_outlined,
                  size: 18,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 8),
                Text(
                  formatTime(ticket.dateTime),
                  style: Styles.textStyleSmall(
                    context,
                    color: AppColor.hintTextColor,
                  ),
                  textScaler: TextScaler.linear(1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
