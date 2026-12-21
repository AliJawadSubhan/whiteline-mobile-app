import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/models/support_tickets/ticket.dart';
import 'package:customerapp/widgets/date_range_dropdown.dart';

class SupportService {
  final ApiClient _apiClient = ApiClient();

  // Get support tickets with pagination
  Future<SupportTicketsResponse> getTickets({
    int page = 1,
    int limit = 10,
    String? status,
    DateRangeFilter? dateFilter,
  }) async {
    try {
      final queryParams = <String, dynamic>{'page': page, 'limit': limit};

      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }
      queryParams['date_filter'] = dateFilter?.name ?? "";

      final response = await _apiClient.get(
        '/api/v1/support/tickets',
        queryParams: queryParams,
      );

      return SupportTicketsResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  // Get single ticket by ID
  Future<SupportTicket> getTicketById(String ticketId) async {
    try {
      final response = await _apiClient.get(
        '/api/v1/support/tickets/$ticketId',
      );
      return SupportTicket.fromJson(response.data['data']);
    } catch (e) {
      rethrow;
    }
  }

  // Create a new ticket
  Future<SupportTicket> createTicket({
    required String bookingId,
    required String subject,
    required String description,
    String? category = "driver",
  }) async {
    try {
      final requestData = {
        'booking_id': bookingId,
        'subject': subject,
        'description': description,
        'category': category,
      };

      final response = await _apiClient.post(
        '/api/v1/support/tickets',
        data: requestData,
      );

      return SupportTicket.fromJson(response.data['data']);
    } catch (e) {
      rethrow;
    }
  }

  // Update ticket status
  Future<SupportTicket> updateTicketStatus({
    required String ticketId,
    required String status,
    String? adminNotes,
  }) async {
    try {
      final requestData = {'status': status};

      if (adminNotes != null) {
        requestData['admin_notes'] = adminNotes;
      }

      final response = await _apiClient.put(
        '/api/v1/support/tickets/$ticketId',
        data: requestData,
      );

      return SupportTicket.fromJson(response.data['data']);
    } catch (e) {
      rethrow;
    }
  }
}
