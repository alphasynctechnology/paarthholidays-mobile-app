import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/enquiry_details_model.dart';
import '../screens/home/bookings/widgets/booking_detail_components.dart';

class SpecialRequestsList extends StatelessWidget {
  final List<SpecialRequest> specialRequests;

  const SpecialRequestsList({
    super.key,
    required this.specialRequests,
  });

  @override
  Widget build(BuildContext context) {
    return BookingSectionCard(
      title: 'Special Requests',
      icon: Icons.auto_awesome_outlined,
      child: Column(
        children: specialRequests
            .map((req) => _SpecialRequestCard(request: req))
            .toList(),
      ),
    );
  }
}

class _SpecialRequestCard extends StatelessWidget {
  final SpecialRequest request;

  const _SpecialRequestCard({required this.request});

  Color _statusColor(String statusLabel) {
    switch (statusLabel.toLowerCase()) {
      case 'confirmed':
        return Colors.green.shade700;
      case 'cancelled':
        return Colors.red.shade700;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusLabel = request.statusLabel;
    final category = request.requestFor.isNotEmpty
        ? '${request.requestFor[0].toUpperCase()}${request.requestFor.substring(1)}'
        : 'Special Request';

    return BookingInnerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  category,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (statusLabel.isNotEmpty)
                BookingTag(
                  label: statusLabel,
                  color: _statusColor(statusLabel),
                ),
            ],
          ),
          if (request.request.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              request.request,
              style: const TextStyle(
                fontSize: 14,
                height: 1.4,
                color: AppColors.textPrimary,
              ),
            ),
          ],
          if (request.forDate.isNotEmpty) ...[
            const SizedBox(height: 10),
            BookingInfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'For Date',
              value: request.forDate,
            ),
          ],
          if (request.confirmedDraft.isNotEmpty)
            BookingInfoRow(
              icon: Icons.notes_outlined,
              label: 'Note',
              value: request.confirmedDraft,
            ),
        ],
      ),
    );
  }
}
