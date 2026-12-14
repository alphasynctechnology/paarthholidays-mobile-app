import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/theme/app_colors.dart';
import '../models/enquiry_details_model.dart';
import '../screens/home/bookings/pdf_viewer_screen.dart';
import '../screens/home/bookings/widgets/booking_detail_components.dart';

class TicketsList extends StatelessWidget {
  final List<BookingTicket> tickets;

  const TicketsList({
    super.key,
    required this.tickets,
  });

  @override
  Widget build(BuildContext context) {
    return BookingSectionCard(
      title: 'Tickets',
      icon: Icons.confirmation_number_outlined,
      child: Column(
        children: tickets.map((ticket) => _TicketCard(ticket: ticket)).toList(),
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final BookingTicket ticket;

  const _TicketCard({required this.ticket});

  IconData _modeIcon(String modeLabel) {
    switch (modeLabel.toLowerCase()) {
      case 'train':
        return Icons.train_outlined;
      case 'flight':
        return Icons.flight_outlined;
      case 'bus':
        return Icons.directions_bus_outlined;
      default:
        return Icons.confirmation_number_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final mode = ticket.modeLabel;
    final title = ticket.sector.isNotEmpty
        ? ticket.sector
        : (mode.isNotEmpty ? '$mode Ticket' : 'Ticket');

    return BookingInnerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (mode.isNotEmpty)
                BookingTag(
                  label: mode,
                  color: AppColors.primary,
                  icon: _modeIcon(mode),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (ticket.ticketDate.isNotEmpty)
            BookingInfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'Date',
              value: ticket.ticketDate,
            ),
          if (ticket.boarding.isNotEmpty)
            BookingInfoRow(
              icon: Icons.location_on_outlined,
              label: 'Boarding',
              value: ticket.boarding,
            ),
          if (ticket.ticketClass.isNotEmpty)
            BookingInfoRow(
              icon: Icons.airline_seat_recline_normal_outlined,
              label: 'Class',
              value: ticket.ticketClass,
            ),
          if (ticket.flightNo.isNotEmpty && ticket.flightNo != '0')
            BookingInfoRow(
              icon: Icons.tag,
              label: mode.toLowerCase() == 'flight' ? 'Flight #' : 'Carrier / #',
              value: ticket.flightNo,
            ),
          if (ticket.pnr.isNotEmpty)
            BookingInfoRow(
              icon: Icons.qr_code_2_outlined,
              label: 'PNR',
              value: ticket.pnr,
            ),
          if (ticket.ticketNumber.isNotEmpty)
            BookingInfoRow(
              icon: Icons.receipt_long_outlined,
              label: 'Ticket #',
              value: ticket.ticketNumber,
            ),
          if (ticket.ticketBookingId.isNotEmpty)
            BookingInfoRow(
              icon: Icons.confirmation_number_outlined,
              label: 'Booking Ref',
              value: ticket.ticketBookingId,
            ),
          if (ticket.attachments.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(ticket.attachments.length, (index) {
                final url = ticket.attachments[index];
                final label = ticket.attachments.length == 1
                    ? 'View Ticket'
                    : 'View Ticket ${index + 1}';
                return OutlinedButton.icon(
                  onPressed: () => Get.to(
                    () => PDFViewerScreen(
                      pdfUrl: url,
                      title: title,
                    ),
                  ),
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: Text(label),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }
}
