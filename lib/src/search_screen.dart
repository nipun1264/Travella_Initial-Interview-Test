import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models.dart';
import 'search_controller.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _location = TextEditingController();
  late DateTime _from, _to;
  int _guests = 2;
  String _price = '0-10000';

  @override
  void initState() {
    super.initState();
    _from = DateTime.now().add(const Duration(days: 1));
    _to = _from.add(const Duration(days: 2));
  }

  @override
  void dispose() {
    _location.dispose();
    super.dispose();
  }

  SearchFilters get _filters =>
      SearchFilters(from: _from, to: _to, guests: _guests, price: _price);
  String _date(DateTime d) => '${d.day}/${d.month}/${d.year}';

  Future<void> _pickDate(bool from) async {
    final selected = await showDatePicker(
        context: context,
        initialDate: from ? _from : _to,
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 730)));
    if (selected != null) {
      setState(() {
        if (from) {
          _from = selected;
          if (!_to.isAfter(_from)) _to = _from.add(const Duration(days: 1));
        } else {
          _to = selected.isAfter(_from)
              ? selected
              : _from.add(const Duration(days: 1));
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SearchStateController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Travela stays'), centerTitle: false),
      body: SafeArea(
          child: Column(children: [
        Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              TextField(
                  controller: _location,
                  onChanged: controller.lookup,
                  decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.location_on_outlined),
                      labelText: 'Where are you going?',
                      border: OutlineInputBorder())),
              if (controller.suggestions.isNotEmpty)
                _Suggestions(
                    items: controller.suggestions,
                    onSelect: (place) {
                      _location.text = place.name;
                      controller.selectLocation(place);
                    }),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _FilterChip(
                    label: 'Check in: ${_date(_from)}',
                    onTap: () => _pickDate(true)),
                _FilterChip(
                    label: 'Check out: ${_date(_to)}',
                    onTap: () => _pickDate(false)),
                _FilterChip(
                    label: 'Guests: $_guests',
                    onTap: () => setState(
                        () => _guests = _guests == 8 ? 1 : _guests + 1)),
                _PriceField(
                    value: _price,
                    onChanged: (v) => setState(() => _price = v)),
              ]),
              const SizedBox(height: 12),
              SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                      onPressed: () => controller.search(_filters),
                      icon: const Icon(Icons.search),
                      label: const Text('Search stays'))),
            ])),
        Expanded(child: _Results(filters: _filters)),
      ])),
    );
  }
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.items, required this.onSelect});
  final List<Location> items;
  final ValueChanged<Location> onSelect;
  @override
  Widget build(BuildContext context) => Material(
      elevation: 3,
      child: ListView.separated(
          shrinkWrap: true,
          itemCount: items.length > 5 ? 5 : items.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) => ListTile(
              dense: true,
              leading: const Icon(Icons.place_outlined),
              title: Text(items[i].name),
              onTap: () => onSelect(items[i]))));
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) =>
      ActionChip(label: Text(label), onPressed: onTap);
}

class _PriceField extends StatelessWidget {
  const _PriceField({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => SizedBox(
      width: 140,
      child: TextFormField(
          initialValue: value,
          keyboardType: TextInputType.number,
          onChanged: onChanged,
          decoration: const InputDecoration(
              labelText: 'Price (min-max)',
              isDense: true,
              border: OutlineInputBorder())));
}

class _Results extends StatelessWidget {
  const _Results({required this.filters});
  final SearchFilters filters;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<SearchStateController>();
    if (state.status == SearchStatus.idle) {
      return const Center(child: Text('Choose a destination to begin.'));
    }
    if (state.status == SearchStatus.error) {
      return Center(
          child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.error_outline, size: 42),
                const SizedBox(height: 10),
                Text(state.error ?? 'Something went wrong',
                    textAlign: TextAlign.center),
                const SizedBox(height: 12),
                OutlinedButton(
                    onPressed: () => state.search(state.lastFilters ?? filters),
                    child: const Text('Retry'))
              ])));
    }
    if (state.status == SearchStatus.empty) {
      return const Center(child: Text('No stays found for those filters.'));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Text(
                state.totalCount == null
                    ? 'Opening search...'
                    : '${state.totalCount} stays',
                style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            if (state.status == SearchStatus.streaming)
              const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2)),
            if (state.status == SearchStatus.done)
              const Icon(Icons.check_circle_outline, color: Colors.green)
          ])),
      const SizedBox(height: 4),
      Expanded(
          child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.stays.length +
                  (state.status == SearchStatus.streaming ? 1 : 0),
              itemBuilder: (_, i) => i == state.stays.length
                  ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: Text('Still receiving stays...')))
                  : _StayCard(stay: state.stays[i]))),
    ]);
  }
}

class _StayCard extends StatelessWidget {
  const _StayCard({required this.stay});
  final Stay stay;
  @override
  Widget build(BuildContext context) => Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
            width: 120,
            height: 132,
            child: stay.images.isEmpty
                ? const ColoredBox(
                    color: Color(0xffe5e7eb),
                    child: Icon(Icons.home_outlined, size: 36))
                : Image.network(stay.images.first,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const ColoredBox(
                        color: Color(0xffe5e7eb),
                        child: Icon(Icons.broken_image_outlined)))),
        Expanded(
            child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(stay.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 5),
                      Text(stay.address,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 10),
                      Row(children: [
                        Text('BDT ${stay.offerPrice ?? stay.price}/night',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        const Spacer(),
                        if (stay.reviewsAverage != null)
                          Text(
                              'Rating ${stay.reviewsAverage!.toStringAsFixed(1)}')
                      ])
                    ]))),
      ]));
}
