import 'dart:math';

import 'package:base_widget_flutter/base_widget_flutter.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // Configure the font once; every BaseTextStyles.instance getter uses it.
  BaseTextStyles.instance = const BaseTextStyles(fontSize: 15);
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'base_widget_flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: '#4F46E5'.toColor()),
      darkTheme: ThemeData(
        colorSchemeSeed: '#4F46E5'.toColor(),
        brightness: .dark,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: const [
          OverlayDemo(),
          AutoLoadDemo(),
          StatesDemo(),
          StylesDemo(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.hourglass_empty),
            label: 'Overlay',
          ),
          NavigationDestination(
            icon: Icon(Icons.cloud_download_outlined),
            label: 'Auto load',
          ),
          NavigationDestination(
            icon: Icon(Icons.view_carousel_outlined),
            label: 'States',
          ),
          NavigationDestination(icon: Icon(Icons.text_fields), label: 'Styles'),
        ],
      ),
    );
  }
}

/// `isLoading` with a blurred overlay and a message, `canPop` with
/// `onPopBlocked`, and `dismissKeyboardOnTap`.
class OverlayDemo extends StatefulWidget {
  const OverlayDemo({super.key});

  @override
  State<OverlayDemo> createState() => _OverlayDemoState();
}

class _OverlayDemoState extends State<OverlayDemo> {
  bool _isSaving = false;
  bool _hasChanges = false;

  Future<void> _save() async {
    setState(() => _isSaving = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _isSaving = false;
        _hasChanges = false;
      });
    }
  }

  // Runs when the user presses back while there are unsaved changes.
  Future<void> _confirmDiscard() async {
    if (_isSaving) return;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your edits have not been saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      setState(() => _hasChanges = false);
    }
  }

  void _changed(String _) {
    if (!_hasChanges) setState(() => _hasChanges = true);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BaseWidget(
      bodyAppBar: AppBar(title: const Text('Edit profile')),
      isLoading: _isSaving,
      loadingMessage: 'Saving profile…',
      loadingBlur: 6,
      // Blocks the back gesture while saving or while there are unsaved
      // edits, and asks the user what to do instead.
      canPop: !_isSaving && !_hasChanges,
      onPopBlocked: _confirmDiscard,
      dismissKeyboardOnTap: true,
      body: ListView(
        padding: const .all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: scheme.primaryContainer,
              child: Text(
                'RP',
                style: BaseTextStyles.instance.bold.copyWith(
                  fontSize: 28,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            onChanged: _changed,
            decoration: const InputDecoration(
              labelText: 'Full name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            onChanged: _changed,
            decoration: const InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            onChanged: _changed,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Bio',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save'),
          ),
          const SizedBox(height: 12),
          Text(
            'Tap Save for the blurred loading overlay. Tap outside a field '
            'to dismiss the keyboard. Type something, then press back to '
            'see the "Discard changes?" prompt.',
            style: BaseTextStyles.instance.regular.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// `BaseFutureView`: give it a function that loads data and it shows the
/// loading spinner, the empty message, the error with a retry button, or
/// your list, all by itself. Pull down to refresh.
class AutoLoadDemo extends StatefulWidget {
  const AutoLoadDemo({super.key});

  @override
  State<AutoLoadDemo> createState() => _AutoLoadDemoState();
}

class _AutoLoadDemoState extends State<AutoLoadDemo> {
  final _random = Random();
  String _query = '';

  // Pretends to be a server: slow, sometimes fails, filters by the search.
  Future<List<_Order>> _fetchOrders() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (_random.nextInt(4) == 0) {
      throw Exception('Server did not answer');
    }
    final query = _query.toLowerCase();
    return [
      for (final order in _orders)
        if (order.title.toLowerCase().contains(query)) order,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BaseWidget(
      dismissKeyboardOnTap: true,
      bodyAppBar: AppBar(
        title: const Text('Auto load'),
        bottom: PreferredSize(
          preferredSize: const .fromHeight(64),
          child: Padding(
            padding: const .fromLTRB(12, 0, 12, 12),
            child: SearchBar(
              hintText: 'Search orders, e.g. "shoes" or "xyz"',
              leading: const Icon(Icons.search),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
        ),
      ),
      body: BaseFutureView<List<_Order>>(
        // A new search text loads again; older answers are ignored.
        loadKey: _query,
        load: _fetchOrders,
        emptyIcon: Icons.search_off,
        emptyTitle: 'No orders found',
        emptyMessage: 'Try a different word, or pull down to refresh.',
        // Show a friendly sentence, never the raw error text.
        errorMessage: (_) => 'Could not load your orders. Please try again.',
        builder: (context, orders) => ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const .all(12),
          itemCount: orders.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) => _OrderTile(order: orders[index]),
        ),
      ),
    );
  }
}

/// `BaseStateView` driven by a segmented button, with pull-to-refresh.
class StatesDemo extends StatefulWidget {
  const StatesDemo({super.key});

  @override
  State<StatesDemo> createState() => _StatesDemoState();
}

class _StatesDemoState extends State<StatesDemo> {
  BaseViewState _state = .content;

  Future<void> _refresh() async {
    setState(() => _state = .loading);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (mounted) setState(() => _state = .content);
  }

  @override
  Widget build(BuildContext context) {
    return BaseWidget(
      bodyAppBar: AppBar(
        title: const Text('Orders'),
        bottom: PreferredSize(
          preferredSize: const .fromHeight(56),
          child: Padding(
            padding: const .fromLTRB(12, 0, 12, 12),
            child: SegmentedButton<BaseViewState>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: BaseViewState.loading,
                  label: Text('Loading'),
                ),
                ButtonSegment(value: BaseViewState.empty, label: Text('Empty')),
                ButtonSegment(value: BaseViewState.error, label: Text('Error')),
                ButtonSegment(
                  value: BaseViewState.content,
                  label: Text('Content'),
                ),
              ],
              selected: {_state},
              onSelectionChanged: (value) =>
                  setState(() => _state = value.first),
            ),
          ),
        ),
      ),
      body: BaseStateView(
        state: _state,
        emptyTitle: 'No orders yet',
        emptyMessage: 'When you place an order, it will show up here.',
        errorMessage: 'Check your connection and try again.',
        onRetry: _refresh,
        onRefresh: _refresh,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const .all(12),
          itemCount: _orders.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) => _OrderTile(order: _orders[index]),
        ),
      ),
    );
  }
}

typedef _Order = ({String title, String status, String price, String color});

const List<_Order> _orders = [
  (title: 'Running shoes', status: 'Delivered', price: r'$89', color: '22C55E'),
  (
    title: 'Wireless earbuds',
    status: 'Shipped',
    price: r'$129',
    color: '3B82F6',
  ),
  (title: 'Coffee beans', status: 'Processing', price: r'$18', color: 'F59E0B'),
  (title: 'Desk lamp', status: 'Delivered', price: r'$45', color: '22C55E'),
  (title: 'Backpack', status: 'Cancelled', price: r'$64', color: 'EF4444'),
  (title: 'Notebook set', status: 'Shipped', price: r'$12', color: '3B82F6'),
];

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final _Order order;

  @override
  Widget build(BuildContext context) {
    final color = order.color.toColor();
    return Card(
      margin: .zero,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(Icons.shopping_bag_outlined, color: color),
        ),
        title: Text(order.title, style: BaseTextStyles.instance.semiBold),
        subtitle: Text(
          order.status,
          style: BaseTextStyles.instance.medium.copyWith(color: color),
        ),
        trailing: Text(order.price, style: BaseTextStyles.instance.bold),
      ),
    );
  }
}

/// `BaseTextStyles` weights, and `HexColor` / `toHex` conversions.
class StylesDemo extends StatelessWidget {
  const StylesDemo({super.key});

  static const _palette = [
    '#4F46E5',
    '#06B6D4',
    '#22C55E',
    '#F59E0B',
    '#EF4444',
    '#EC4899',
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final styles = BaseTextStyles.instance;
    final weights = [
      ('thin', 'w100', styles.thin),
      ('light', 'w300', styles.light),
      ('regular', 'w400', styles.regular),
      ('medium', 'w500', styles.medium),
      ('semiBold', 'w600', styles.semiBold),
      ('bold', 'w700', styles.bold),
      ('black', 'w900', styles.black),
    ];

    return BaseWidget(
      bodyAppBar: AppBar(title: const Text('Styles')),
      body: ListView(
        padding: const .all(20),
        children: [
          Text('BaseTextStyles', style: styles.bold),
          const SizedBox(height: 12),
          for (final (name, weight, style) in weights)
            Padding(
              padding: const .symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'The quick brown fox',
                      style: style.copyWith(fontSize: 20),
                    ),
                  ),
                  Text(
                    '.$name · $weight',
                    style: styles.regular.copyWith(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 28),
          Text('Hex colours', style: styles.bold),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final hex in _palette)
                Column(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: hex.toColor(),
                        borderRadius: .circular(14),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      hex.toColor().toHex(),
                      style: styles.medium.copyWith(fontSize: 11),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
