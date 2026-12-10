import 'package:flutter/material.dart';

import '../app_state.dart';
import '../constants.dart';
import '../models.dart';
import '../widgets/common.dart';
import 'room_detail_page.dart';

enum _SizeFilter { all, small, medium, large }

class RoomsPage extends StatefulWidget {
  const RoomsPage({super.key});

  @override
  State<RoomsPage> createState() => _RoomsPageState();
}

class _RoomsPageState extends State<RoomsPage> {
  String _query = '';
  _SizeFilter _size = _SizeFilter.all;
  bool _onlyFree = false;

  bool _matches(Room r) {
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      final text = '${r.name} ${r.building} ${r.id} ${r.facilities.join(' ')}'
          .toLowerCase();
      if (!text.contains(q)) return false;
    }
    switch (_size) {
      case _SizeFilter.small:
        if (r.capacity > 30) return false;
        break;
      case _SizeFilter.medium:
        if (r.capacity <= 30 || r.capacity > 60) return false;
        break;
      case _SizeFilter.large:
        if (r.capacity <= 60) return false;
        break;
      case _SizeFilter.all:
        break;
    }
    if (_onlyFree && !appState.isFreeNow(r.id)) return false;
    return true;
  }

  Widget _chip(String label, _SizeFilter value) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _size == value,
        selectedColor: lightorange,
        onSelected: (_) => setState(() => _size = value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgorund,
      appBar: AppBar(
        backgroundColor: maroon,
        foregroundColor: white,
        title: const Text('All rooms'),
      ),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final rooms = appState.rooms.where(_matches).toList();
          return PageBody(
            children: [
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: fieldDecoration(
                  'Search room, building, facility…',
                  Icons.search,
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _chip('All sizes', _SizeFilter.all),
                    _chip('≤ 30 seats', _SizeFilter.small),
                    _chip('31–60 seats', _SizeFilter.medium),
                    _chip('> 60 seats', _SizeFilter.large),
                    FilterChip(
                      label: const Text('Free now'),
                      selected: _onlyFree,
                      selectedColor: lightorange,
                      onSelected: (v) => setState(() => _onlyFree = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (rooms.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Text(
                    'No rooms match your search.',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ...rooms.map(
                  (r) => RoomCard(
                    room: r,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RoomDetailPage(room: r),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
