import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticket_app/domain/models/ticket.dart';
import 'package:ticket_app/domain/repositories/ticket_repository.dart';

class TicketListController extends StateNotifier<AsyncValue<List<Ticket>>> {
  TicketListController(this._repository) : super(const AsyncValue.loading());

  final TicketRepository _repository;

  Future<void> loadTickets() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.getTickets());
  }

  Future<void> addTicket(Ticket ticket) async {
    await _repository.saveTicket(ticket);
    await loadTickets();
  }

  Future<void> deleteTicket(String id) async {
    await _repository.deleteTicket(id);
    await loadTickets();
  }
}
