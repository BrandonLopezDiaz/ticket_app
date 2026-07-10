import 'package:hive/hive.dart';
import 'package:ticket_app/domain/models/ticket.dart';
import 'package:ticket_app/domain/repositories/ticket_repository.dart';

class HiveTicketRepository implements TicketRepository {
  HiveTicketRepository(this._box);

  final Box<Map> _box;

  @override
  Future<void> saveTicket(Ticket ticket) async {
    await _box.put(ticket.id, ticket.toMap());
  }

  @override
  Future<List<Ticket>> getTickets() async {
    final tickets = _box.values
        .map((entry) => Ticket.fromMap(entry.cast<dynamic, dynamic>()))
        .toList();

    tickets.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return tickets;
  }

  @override
  Future<Ticket?> getTicketById(String id) async {
    final ticket = _box.get(id);
    if (ticket == null) {
      return null;
    }
    return Ticket.fromMap(ticket.cast<dynamic, dynamic>());
  }

  @override
  Future<void> deleteTicket(String id) async {
    await _box.delete(id);
  }
}
