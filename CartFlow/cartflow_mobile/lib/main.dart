import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'models/shop_data.dart';
import 'services/store_api.dart';

const _driveFileScope = 'https://www.googleapis.com/auth/drive.file';
const _green = Color(0xFF176B52);
const _ink = Color(0xFF172B26);
const _muted = Color(0xFF66756F);
const _canvas = Color(0xFFF4F7F5);

void main() {
  runApp(const CartFlowApp());
}

class CartFlowApp extends StatelessWidget {
  const CartFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CartFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _green,
          primary: _green,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: _canvas,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: _canvas,
          foregroundColor: _ink,
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: _canvas,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const ShopHome(),
    );
  }
}

class ShopHome extends StatefulWidget {
  const ShopHome({super.key});

  @override
  State<ShopHome> createState() => _ShopHomeState();
}

class _ShopHomeState extends State<ShopHome> {
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: [_driveFileScope]);
  final StoreApi _api = StoreApi();

  GoogleSignInAccount? _account;
  ShopData _data = const ShopData();
  final Map<String, int> _cart = {};
  int _tab = 0;
  bool _busy = false;

  @override
  void dispose() {
    _api.close();
    super.dispose();
  }

  Future<String> _accessToken() async {
    final account = _account;
    if (account == null) throw StateError('Connect Google Drive to continue.');
    final token = (await account.authentication).accessToken;
    if (token == null || token.isEmpty) {
      throw StateError(
        'Google did not provide a Drive access token. Reconnect Drive.',
      );
    }
    return token;
  }

  Future<void> _connectDrive() async {
    setState(() => _busy = true);
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return;
      final token = (await account.authentication).accessToken;
      if (token == null || token.isEmpty) {
        throw StateError('Google did not provide a Drive access token.');
      }
      final data = await _api.load(token);
      if (!mounted) return;
      setState(() {
        _account = account;
        _data = data;
      });
      _message(
        'Connected to ${account.email}. Your shop data is in Google Drive.',
      );
    } catch (error) {
      if (mounted) _message(_friendlyError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _disconnectDrive() async {
    await _googleSignIn.signOut();
    if (!mounted) return;
    setState(() {
      _account = null;
      _data = const ShopData();
      _cart.clear();
    });
  }

  Future<bool> _save(ShopData updated) async {
    setState(() => _busy = true);
    try {
      await _api.save(await _accessToken(), updated);
      if (!mounted) return false;
      setState(() => _data = updated);
      return true;
    } catch (error) {
      if (mounted) _message(_friendlyError(error));
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editProduct([ShopProduct? current]) async {
    final product = await showDialog<ShopProduct>(
      context: context,
      builder: (context) => ProductEditor(product: current),
    );
    if (product == null || !mounted) return;
    final duplicate = _data.products.any(
      (item) => item.barcode == product.barcode && item.id != product.id,
    );
    if (duplicate) {
      _message('That QR/barcode value is already assigned to another product.');
      return;
    }
    final products = [..._data.products];
    final index = products.indexWhere((item) => item.id == product.id);
    if (index < 0) {
      products.insert(0, product);
    } else {
      products[index] = product;
    }
    if (await _save(_data.copyWith(products: products))) {
      _message(
        current == null ? 'Product saved to Drive.' : 'Product updated.',
      );
    }
  }

  Future<void> _deleteProduct(ShopProduct product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove product?'),
        content: Text(
          '${product.name} will be removed from the shop catalog. Past sales will keep their saved item details.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final products = _data.products
        .where((item) => item.id != product.id)
        .toList();
    if (await _save(_data.copyWith(products: products))) {
      setState(() => _cart.remove(product.id));
      _message('Product removed.');
    }
  }

  Future<void> _scan() async {
    if (_account == null) {
      _message('Connect Google Drive before scanning products.');
      return;
    }
    final barcode = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (context) => const ScannerPage()),
    );
    if (barcode != null && mounted) _addToCart(barcode);
  }

  void _addToCart(String barcode) {
    final product = _data.products
        .where((item) => item.barcode == barcode)
        .firstOrNull;
    if (product == null) {
      _message('No product found for QR/barcode: $barcode');
      return;
    }
    final inCart = _cart[product.id] ?? 0;
    if (inCart >= product.stock) {
      _message('${product.name} is out of stock.');
      return;
    }
    setState(() {
      _cart[product.id] = inCart + 1;
      _tab = 2;
    });
    _message('${product.name} added to checkout.');
  }

  Future<void> _checkout() async {
    if (_cart.isEmpty) {
      _message('Scan or add a product before checkout.');
      return;
    }
    final total = _cart.entries.fold<double>(0, (sum, entry) {
      final product = _data.products.firstWhere((item) => item.id == entry.key);
      return sum + product.price * entry.value;
    });
    final details = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => CheckoutDialog(total: total),
    );
    if (details == null || !mounted) return;

    final unavailable = _cart.entries.any((entry) {
      final product = _data.products.firstWhere((item) => item.id == entry.key);
      return entry.value > product.stock;
    });
    if (unavailable) {
      _message('Stock changed. Review the basket before recording this sale.');
      return;
    }

    final lines = <ShopSaleLine>[];
    final products = _data.products.map((product) {
      final quantity = _cart[product.id] ?? 0;
      if (quantity == 0) return product;
      lines.add(
        ShopSaleLine(
          productId: product.id,
          productName: product.name,
          barcode: product.barcode,
          unitPrice: product.price,
          quantity: quantity,
        ),
      );
      return ShopProduct(
        id: product.id,
        name: product.name,
        barcode: product.barcode,
        category: product.category,
        price: product.price,
        stock: product.stock - quantity,
      );
    }).toList();

    final sale = ShopSale(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      customerName: details['name']!,
      customerPhone: details['phone']!,
      items: lines,
      total: double.parse(total.toStringAsFixed(2)),
      createdAt: DateTime.now().toUtc(),
      paymentMethod: details['payment']!,
    );
    if (await _save(
      _data.copyWith(products: products, sales: [sale, ..._data.sales]),
    )) {
      setState(() => _cart.clear());
      _message('Sale saved to Drive. Stock has been updated.');
    }
  }

  void _setQuantity(ShopProduct product, int quantity) {
    if (quantity <= 0) {
      setState(() => _cart.remove(product.id));
      return;
    }
    if (quantity > product.stock) {
      _message('Only ${product.stock} ${product.name} available.');
      return;
    }
    setState(() => _cart[product.id] = quantity);
  }

  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _friendlyError(Object error) {
    if (error is StoreApiException) return error.message;
    if (error is StateError) return error.message;
    if (error is TimeoutException) return _api.connectionHint;
    return 'Could not complete the request: $error';
  }

  @override
  Widget build(BuildContext context) {
    final connected = _account != null;
    final destinations = const [
      NavigationDestination(
        icon: Icon(Icons.space_dashboard_outlined),
        label: 'Home',
      ),
      NavigationDestination(
        icon: Icon(Icons.inventory_2_outlined),
        label: 'Products',
      ),
      NavigationDestination(
        icon: Icon(Icons.shopping_basket_outlined),
        label: 'Checkout',
      ),
      NavigationDestination(
        icon: Icon(Icons.receipt_long_outlined),
        label: 'Sales',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CartFlow',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (connected)
            IconButton(
              tooltip: 'Disconnect Google Drive',
              onPressed: _busy ? null : _disconnectDrive,
              icon: const Icon(Icons.cloud_done_outlined),
            )
          else
            TextButton.icon(
              onPressed: _busy ? null : _connectDrive,
              icon: const Icon(Icons.add_to_drive_outlined),
              label: const Text('Connect Drive'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _busy
          ? const Center(child: CircularProgressIndicator())
          : connected
          ? IndexedStack(
              index: _tab,
              children: [
                _homePage(),
                _productsPage(),
                _checkoutPage(),
                _salesPage(),
              ],
            )
          : _welcomePage(),
      floatingActionButton: connected && _tab == 1
          ? FloatingActionButton.extended(
              onPressed: _busy ? null : () => _editProduct(),
              icon: const Icon(Icons.add),
              label: const Text('Add product'),
            )
          : null,
      bottomNavigationBar: connected
          ? NavigationBar(
              selectedIndex: _tab,
              destinations: destinations,
              onDestinationSelected: (index) => setState(() => _tab = index),
            )
          : null,
    );
  }

  Widget _welcomePage() => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _green.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(
              Icons.storefront_outlined,
              size: 52,
              color: _green,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Your shop, in your pocket.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Connect the shop’s Google Drive to manage products, scan QR codes, and record customer sales.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, height: 1.5, color: _muted),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _busy ? null : _connectDrive,
            icon: const Icon(Icons.add_to_drive),
            label: const Text('Connect shop Google Drive'),
          ),
          const SizedBox(height: 10),
          const Text(
            'CartFlow creates a shop data file in the connected Drive.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: _muted),
          ),
        ],
      ),
    ),
  );

  Widget _homePage() {
    final stockCount = _data.products.fold<int>(
      0,
      (sum, product) => sum + product.stock,
    );
    final salesTotal = _data.sales.fold<double>(
      0,
      (sum, sale) => sum + sale.total,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      children: [
        Text(
          'Good day${_account == null ? '' : ', ${_account!.displayName ?? 'Shop owner'}'}',
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Here is your store at a glance.',
          style: TextStyle(color: _muted),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                label: 'Products',
                value: '${_data.products.length}',
                icon: Icons.inventory_2_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                label: 'Units in stock',
                value: '$stockCount',
                icon: Icons.warehouse_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                label: 'Sales',
                value: '${_data.sales.length}',
                icon: Icons.receipt_long_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                label: 'Sales total',
                value: _money(salesTotal),
                icon: Icons.payments_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _SectionTitle(title: 'Quick actions'),
        const SizedBox(height: 10),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          onPressed: _busy ? null : _scan,
          icon: const Icon(Icons.qr_code_scanner),
          label: const Text('Scan product and start sale'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
          onPressed: () => setState(() => _tab = 1),
          icon: const Icon(Icons.add_box_outlined),
          label: const Text('Manage products'),
        ),
        const SizedBox(height: 22),
        _SectionTitle(
          title: 'Recent sales',
          action: 'View all',
          onTap: () => setState(() => _tab = 3),
        ),
        const SizedBox(height: 8),
        if (_data.sales.isEmpty)
          const _EmptyState(
            icon: Icons.receipt_long_outlined,
            text: 'Completed sales will appear here.',
          )
        else
          ..._data.sales.take(3).map(_saleTile),
      ],
    );
  }

  Widget _productsPage() => ListView(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
    children: [
      const Text(
        'Products',
        style: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w800,
          color: _ink,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        '${_data.products.length} products · stored in your Drive',
        style: const TextStyle(color: _muted),
      ),
      const SizedBox(height: 16),
      if (_data.products.isEmpty)
        const _EmptyState(
          icon: Icons.inventory_2_outlined,
          text: 'Add your first product and give it a QR/barcode value.',
        )
      else
        ..._data.products.map(_productTile),
    ],
  );

  Widget _checkoutPage() {
    final entries = _cart.entries.toList();
    final total = entries.fold<double>(0, (sum, entry) {
      final product = _data.products.firstWhere((item) => item.id == entry.key);
      return sum + product.price * entry.value;
    });
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      children: [
        const Text(
          'Checkout',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Scan products, add customer details, then record the sale.',
          style: TextStyle(color: _muted),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: _busy ? null : _scan,
          icon: const Icon(Icons.qr_code_scanner),
          label: const Text('Scan a product'),
        ),
        const SizedBox(height: 12),
        if (entries.isEmpty)
          const _EmptyState(
            icon: Icons.shopping_basket_outlined,
            text: 'Your checkout basket is empty.',
          )
        else ...[
          ...entries.map((entry) {
            final product = _data.products.firstWhere(
              (item) => item.id == entry.key,
            );
            return Card(
              child: ListTile(
                title: Text(
                  product.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${_money(product.price)} each · ${_money(product.price * entry.value)}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => _setQuantity(product, entry.value - 1),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text(
                      '${entry.value}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      onPressed: () => _setQuantity(product, entry.value + 1),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 14),
          _SummaryRow(label: 'Total', value: _money(total), bold: true),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _checkout,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text('Customer details and payment · ${_money(total)}'),
          ),
        ],
      ],
    );
  }

  Widget _salesPage() => ListView(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
    children: [
      const Text(
        'Sales history',
        style: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w800,
          color: _ink,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        '${_data.sales.length} recorded sales',
        style: const TextStyle(color: _muted),
      ),
      const SizedBox(height: 16),
      if (_data.sales.isEmpty)
        const _EmptyState(
          icon: Icons.receipt_long_outlined,
          text: 'Your sales history will appear here.',
        )
      else
        ..._data.sales.map(_saleTile),
    ],
  );

  Widget _productTile(ShopProduct product) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      contentPadding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: _green.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(13),
        ),
        child: const Icon(Icons.local_grocery_store_outlined, color: _green),
      ),
      title: Text(
        product.name,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${product.category.isEmpty ? 'General' : product.category} · ${product.stock} in stock\n${_money(product.price)}',
      ),
      isThreeLine: true,
      trailing: Wrap(
        spacing: 0,
        children: [
          IconButton(
            tooltip: 'Show product QR',
            onPressed: () => _showProductQr(product),
            icon: const Icon(Icons.qr_code_2),
          ),
          IconButton(
            tooltip: 'Edit product',
            onPressed: _busy ? null : () => _editProduct(product),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<String>(
            tooltip: 'More product actions',
            onSelected: (action) {
              if (action == 'remove') _deleteProduct(product);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'remove', child: Text('Remove product')),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _saleTile(ShopSale sale) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      leading: const CircleAvatar(
        backgroundColor: Color(0xFFE7F2ED),
        child: Icon(Icons.receipt_long_outlined, color: _green),
      ),
      title: Text(
        sale.customerName,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${sale.customerPhone} · ${sale.items.length} item types · ${sale.paymentMethod}\n${_dateTime(sale.createdAt)}',
      ),
      isThreeLine: true,
      trailing: Text(
        _money(sale.total),
        style: const TextStyle(fontWeight: FontWeight.w800, color: _green),
      ),
    ),
  );

  void _showProductQr(ShopProduct product) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QrImageView(data: product.barcode, size: 210),
            const SizedBox(height: 8),
            SelectableText(
              product.barcode,
              style: const TextStyle(color: _muted),
            ),
            const SizedBox(height: 8),
            Text('${_money(product.price)} · ${product.stock} in stock'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}

class ProductEditor extends StatefulWidget {
  const ProductEditor({super.key, this.product});

  final ShopProduct? product;

  @override
  State<ProductEditor> createState() => _ProductEditorState();
}

class _ProductEditorState extends State<ProductEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _barcode;
  late final TextEditingController _category;
  late final TextEditingController _price;
  late final TextEditingController _stock;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _name = TextEditingController(text: product?.name ?? '');
    _barcode = TextEditingController(
      text: product?.barcode ?? 'CF-${DateTime.now().microsecondsSinceEpoch}',
    );
    _category = TextEditingController(text: product?.category ?? '');
    _price = TextEditingController(
      text: product?.price.toStringAsFixed(2) ?? '',
    );
    _stock = TextEditingController(text: product?.stock.toString() ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _barcode.dispose();
    _category.dispose();
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.product == null ? 'Add product' : 'Edit product'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Product name'),
              validator: _required,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _barcode,
              decoration: const InputDecoration(
                labelText: 'SKU / QR code value',
              ),
              validator: _required,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _category,
              decoration: const InputDecoration(
                labelText: 'Category (optional)',
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Price'),
              validator: (value) {
                final price = double.tryParse(value ?? '');
                return price == null || price <= 0
                    ? 'Enter a price greater than zero'
                    : null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _stock,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stock quantity'),
              validator: (value) {
                final stock = int.tryParse(value ?? '');
                return stock == null || stock < 0 ? 'Enter zero or more' : null;
              },
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          final product = ShopProduct(
            id:
                widget.product?.id ??
                DateTime.now().microsecondsSinceEpoch.toString(),
            name: _name.text.trim(),
            barcode: _barcode.text.trim(),
            category: _category.text.trim(),
            price: double.parse(double.parse(_price.text).toStringAsFixed(2)),
            stock: int.parse(_stock.text),
          );
          Navigator.pop(context, product);
        },
        child: const Text('Save product'),
      ),
    ],
  );
}

class CheckoutDialog extends StatefulWidget {
  const CheckoutDialog({super.key, required this.total});

  final double total;

  @override
  State<CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends State<CheckoutDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String _payment = 'Cash';

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Customer and payment'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Sale total: ${_money(widget.total)}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: _green,
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Customer name'),
              validator: (value) => value == null || value.trim().length < 2
                  ? 'Enter the customer name'
                  : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone number'),
              validator: (value) {
                final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
                return digits.length < 7 ? 'Enter a valid phone number' : null;
              },
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _payment,
              decoration: const InputDecoration(labelText: 'Payment method'),
              items: const ['Cash', 'Card', 'Other']
                  .map(
                    (method) =>
                        DropdownMenuItem(value: method, child: Text(method)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _payment = value ?? 'Cash'),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          Navigator.pop(context, {
            'name': _name.text.trim(),
            'phone': _phone.text.trim(),
            'payment': _payment,
          });
        },
        child: const Text('Record sale'),
      ),
    ],
  );
}

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  bool _handled = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Scan product QR')),
    body: Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          onDetect: (capture) {
            if (_handled) return;
            final value = capture.barcodes
                .map((barcode) => barcode.rawValue)
                .whereType<String>()
                .firstOrNull;
            if (value == null || value.isEmpty) return;
            _handled = true;
            Navigator.of(context).pop(value);
          },
        ),
        Center(
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 3),
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: 38,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: .62),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(
              'Place the product QR code inside the frame.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _green),
          const SizedBox(height: 14),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 3),
          Text(label, style: const TextStyle(fontSize: 12, color: _muted)),
        ],
      ),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.action, this.onTap});

  final String title;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
      ),
      if (action != null) TextButton(onPressed: onTap, child: Text(action!)),
    ],
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(vertical: 20),
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      children: [
        Icon(icon, size: 34, color: _muted),
        const SizedBox(height: 10),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: _muted, height: 1.4),
        ),
      ],
    ),
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: TextStyle(
          fontSize: bold ? 18 : 15,
          fontWeight: bold ? FontWeight.w800 : FontWeight.normal,
        ),
      ),
      Text(
        value,
        style: TextStyle(
          fontSize: bold ? 20 : 15,
          fontWeight: FontWeight.w800,
          color: bold ? _green : _ink,
        ),
      ),
    ],
  );
}

String _money(double value) => '₹${value.toStringAsFixed(2)}';

String _dateTime(DateTime value) {
  final date = value.toLocal();
  return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} '
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}
