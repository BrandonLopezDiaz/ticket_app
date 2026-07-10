import 'package:ticket_app/domain/models/ticket.dart';

abstract class TicketRepository {
  Future<void> saveTicket(Ticket ticket);
  Future<List<Ticket>> getTickets();
  Future<Ticket?> getTicketById(String id);
  Future<void> deleteTicket(String id);
}
