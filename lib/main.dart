
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StoreDb.instance.database;
  runApp(const SozApp());
}

// =====================================================
// التطبيق الرئيسي
// =====================================================

class SozApp extends StatelessWidget {
  const SozApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SOZ Store',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB88746),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F6F2),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomePage(),
      ),
    );
  }
}

// =====================================================
// نموذج المنتج
// =====================================================

class Product {
  final int? id;
  final String name;
  final String category;
  final String description;
  final String image;
  final double price;
  final int stock;
  final String brand;
  final String model;
  final String colors;
  final String sizes;
  final double discount;

  const Product({
    this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.image,
    required this.price,
    required this.stock,
    this.brand = '',
    this.model = '',
    this.colors = '',
    this.sizes = '',
    this.discount = 0,
  });

  double get finalPrice {
    return price - (price * discount / 100);
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'image': image,
      'price': price,
      'stock': stock,
      'brand': brand,
      'model': model,
      'colors': colors,
      'sizes': sizes,
      'discount': discount,
    };
  }

  factory Product.fromMap(Map<String, Object?> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      category: map['category'] as String? ?? '',
      description: map['description'] as String? ?? '',
      image: map['image'] as String? ?? '',
      price: (map['price'] as num? ?? 0).toDouble(),
      stock: (map['stock'] as num? ?? 0).toInt(),
      brand: map['brand'] as String? ?? '',
      model: map['model'] as String? ?? '',
      colors: map['colors'] as String? ?? '',
      sizes: map['sizes'] as String? ?? '',
      discount: (map['discount'] as num? ?? 0).toDouble(),
    );
  }
}

// =====================================================
// قاعدة البيانات
// =====================================================

class StoreDb {
  StoreDb._();

  static final instance = StoreDb._();

  Database? _db;

  final defaultCategories = [
    'الموبايلات والهواتف',
    'كفرات وحماية الهواتف',
    'شواحن وكوابل',
    'سماعات وإكسسوارات',
    'لابتوبات وكمبيوترات',
    'الشاشات والطابعات',
    'الشبكات والراوترات',
    'الكاميرات والمراقبة',
    'الإلكترونيات',
    'الأدوات الكهربائية',
    'الأجهزة المنزلية',
    'أدوات المطبخ',
    'المستلزمات المنزلية',
    'الإنارة والطاقة الشمسية',
    'ملابس رجالية',
    'ملابس نسائية',
    'ملابس أطفال',
    'أحذية',
    'حقائب وإكسسوارات',
    'ساعات ومجوهرات',
    'الجمال والعناية الشخصية',
    'الألعاب والأطفال',
    'الرياضة واللياقة',
    'الكتب والقرطاسية',
    'مستلزمات السيارات',
    'العدد والأدوات',
    'مستلزمات الحيوانات',
    'السوبرماركت والمواد الغذائية',
    'أقسام أخرى',
  ];

  Future<Database> get database async {
    if (_db != null) return _db!;

    final dbPath = p.join(
      await getDatabasesPath(),
      'soz_store.db',
    );

    _db = await openDatabase(
      dbPath,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE products(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            category TEXT,
            description TEXT,
            image TEXT,
            price REAL,
            stock INTEGER,
            brand TEXT DEFAULT '',
            model TEXT DEFAULT '',
            colors TEXT DEFAULT '',
            sizes TEXT DEFAULT '',
            discount REAL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE categories(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT UNIQUE
          )
        ''');

        await db.execute('''
          CREATE TABLE orders(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            customer TEXT,
            phone TEXT,
            address TEXT,
            items TEXT,
            total REAL,
            created_at TEXT,
            status TEXT
          )
        ''');

        for (final category in defaultCategories) {
          await db.insert('categories', {'name': category});
        }

        final samples = [
          ['هاتف ذكي', 'الموبايلات والهواتف', 150, 8],
          ['كفر هاتف', 'كفرات وحماية الهواتف', 5, 30],
          ['شاحن سريع', 'شواحن وكوابل', 12, 20],
          ['سماعات لاسلكية', 'سماعات وإكسسوارات', 25, 15],
          ['لابتوب', 'لابتوبات وكمبيوترات', 450, 4],
          ['كاميرا مراقبة', 'الكاميرات والمراقبة', 35, 10],
          ['راوتر إنترنت', 'الشبكات والراوترات', 28, 12],
          ['خلاط كهربائي', 'الأجهزة المنزلية', 32, 8],
          ['مصباح LED', 'الإنارة والطاقة الشمسية', 8, 25],
          ['جاكيت رجالي', 'ملابس رجالية', 29, 12],
          ['فستان نسائي', 'ملابس نسائية', 28, 8],
          ['طقم أطفال', 'ملابس أطفال', 15, 14],
          ['حذاء رياضي', 'أحذية', 24, 9],
          ['حقيبة يد', 'حقائب وإكسسوارات', 18, 7],
          ['ساعة يد', 'ساعات ومجوهرات', 26, 5],
          ['طقم أواني مطبخ', 'أدوات المطبخ', 35, 6],
          ['أدوات تنظيف', 'المستلزمات المنزلية', 10, 20],
          ['كرة قدم', 'الرياضة واللياقة', 14, 10],
        ];

        for (final item in samples) {
          await db.insert('products', {
            'name': item[0],
            'category': item[1],
            'description': 'منتج متوفر في متجر SOZ.',
            'image': '',
            'price': item[2],
            'stock': item[3],
            'brand': '',
            'model': '',
            'colors': '',
            'sizes': '',
            'discount': 0,
          });
        }
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE products ADD COLUMN brand TEXT DEFAULT ''",
          );
          await db.execute(
            "ALTER TABLE products ADD COLUMN model TEXT DEFAULT ''",
          );
          await db.execute(
            "ALTER TABLE products ADD COLUMN colors TEXT DEFAULT ''",
          );
          await db.execute(
            "ALTER TABLE products ADD COLUMN sizes TEXT DEFAULT ''",
          );
          await db.execute(
            "ALTER TABLE products ADD COLUMN discount REAL DEFAULT 0",
          );

          await db.execute('''
            CREATE TABLE categories(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT UNIQUE
            )
          ''');

          for (final category in defaultCategories) {
            await db.insert(
              'categories',
              {'name': category},
              conflictAlgorithm: ConflictAlgorithm.ignore,
            );
          }
        }
      },
    );

    return _db!;
  }

  Future<void> ensureCategories() async {
    final db = await database;

    for (final category in defaultCategories) {
      await db.insert(
        'categories',
        {'name': category},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<List<String>> categories() async {
    await ensureCategories();

    final rows = await (await database).query(
      'categories',
      orderBy: 'name ASC',
    );

    return rows.map((row) => row['name'] as String).toList();
  }

  Future<void> addCategory(String name) async {
    await (await database).insert(
      'categories',
      {'name': name.trim()},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<Product>> products() async {
    final rows = await (await database).query(
      'products',
      orderBy: 'id DESC',
    );

    return rows.map(Product.fromMap).toList();
  }

  Future<void> addProduct(Product product) async {
    final data = product.toMap();
    data.remove('id');

    await (await database).insert('products', data);
  }

  Future<void> updateProduct(Product product) async {
    await (await database).update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<void> deleteProduct(int id) async {
    await (await database).delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> saveOrder(
    String customer,
    String phone,
    String address,
    String items,
    double total,
  ) async {
    final db = await database;

    await db.insert('orders', {
      'customer': customer,
      'phone': phone,
      'address': address,
      'items': items,
      'total': total,
      'created_at': DateTime.now().toIso8601String(),
      'status': 'جديد',
    });
  }

  Future<List<Map<String, Object?>>> orders() async {
    return (await database).query(
      'orders',
      orderBy: 'id DESC',
    );
  }
}

// =====================================================
// الصفحة الرئيسية
// =====================================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Product> products = [];
  List<String> categories = [];

  final Map<int, int> cart = {};

  String category = 'الكل';
  String search = '';

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final result = await StoreDb.instance.products();
    final categoryResult = await StoreDb.instance.categories();

    if (!mounted) return;

    setState(() {
      products = result;
      categories = categoryResult;
    });
  }

  List<Product> get visible {
    return products.where((product) {
      final matchesCategory =
          category == 'الكل' || product.category == category;

      final text = search.trim().toLowerCase();

      final matchesSearch = text.isEmpty ||
          product.name.toLowerCase().contains(text) ||
          product.brand.toLowerCase().contains(text) ||
          product.model.toLowerCase().contains(text) ||
          product.category.toLowerCase().contains(text);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  int get count {
    return cart.values.fold(0, (a, b) => a + b);
  }

  double get total {
    return cart.entries.fold(0, (sum, entry) {
      final matches = products.where(
        (product) => product.id == entry.key,
      );

      final item = matches.isEmpty ? null : matches.first;

      return sum + (item?.finalPrice ?? 0) * entry.value;
    });
  }

  void add(Product product) {
    if (product.id == null) return;

    final current = cart[product.id!] ?? 0;

    if (current >= product.stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الكمية المتوفرة غير كافية')),
      );
      return;
    }

    setState(() {
      cart[product.id!] = current + 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تمت إضافة المنتج إلى السلة')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'SOZ',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminPage(onChanged: load),
                ),
              );
              load();
            },
            icon: const Icon(Icons.admin_panel_settings_outlined),
          ),
          Stack(
            children: [
              IconButton(
                onPressed: openCart,
                icon: const Icon(Icons.shopping_bag_outlined),
              ),
              if (count > 0)
                Positioned(
                  left: 5,
                  top: 4,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: Colors.red,
                    child: Text(
                      '$count',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF29231D),
                    Color(0xFF80613D),
                  ],
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SOZ - متجر شامل',
                    style: TextStyle(
                      color: Color(0xFFE7C18A),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'كل ما تحتاجه في مكان واحد',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'تسوق الإلكترونيات والملابس والأدوات المنزلية والمزيد',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            TextField(
              onChanged: (value) {
                setState(() {
                  search = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'ابحث عن منتج أو ماركة أو موديل...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'الأقسام',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              height: 43,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  'الكل',
                  ...categories,
                ].map((c) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: category == c,
                      onSelected: (_) {
                        setState(() {
                          category = c;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'المنتجات',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                Text(
                  '${visible.length} منتجات',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),

            const SizedBox(height: 12),

            if (visible.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: Text('لا توجد منتجات مطابقة'),
                ),
              ),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visible.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: .62,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final product = visible[index];

                return InkWell(
                  onTap: () => showProduct(product),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: product.image.isNotEmpty
                              ? Image.network(
                                  product.image,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) {
                                    return const Icon(
                                      Icons.shopping_bag_outlined,
                                      size: 60,
                                      color: Color(0xFF9A815F),
                                    );
                                  },
                                )
                              : Container(
                                  color: const Color(0xFFF0ECE5),
                                  child: const Icon(
                                    Icons.shopping_bag_outlined,
                                    size: 60,
                                    color: Color(0xFF9A815F),
                                  ),
                                ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (product.brand.isNotEmpty)
                                Text(
                                  product.brand,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              const SizedBox(height: 4),
                              if (product.discount > 0)
                                Text(
                                  product.price.toStringAsFixed(2),
                                  style: const TextStyle(
                                    decoration: TextDecoration.lineThrough,
                                    color: Colors.grey,
                                  ),
                                ),
                              Text(
                                product.finalPrice.toStringAsFixed(2),
                                style: const TextStyle(
                                  color: Color(0xFF9A682E),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'المتوفر: ${product.stock}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 5),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: product.stock > 0
                                      ? () => add(product)
                                      : null,
                                  child: const Text('أضف إلى السلة'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void showProduct(Product product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (product.image.isNotEmpty)
                  Image.network(
                    product.image,
                    height: 190,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) {
                      return const Icon(Icons.shopping_bag, size: 90);
                    },
                  )
                else
                  const Icon(
                    Icons.shopping_bag_outlined,
                    size: 90,
                    color: Color(0xFF9A815F),
                  ),
                const SizedBox(height: 12),
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('القسم: ${product.category}'),
                if (product.brand.isNotEmpty)
                  Text('الماركة: ${product.brand}'),
                if (product.model.isNotEmpty)
                  Text('الموديل: ${product.model}'),
                if (product.colors.isNotEmpty)
                  Text('الألوان: ${product.colors}'),
                if (product.sizes.isNotEmpty)
                  Text('المقاسات: ${product.sizes}'),
                const SizedBox(height: 8),
                Text(product.description),
                const SizedBox(height: 8),
                Text(
                  'السعر: ${product.finalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text('المتوفر: ${product.stock}'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: product.stock > 0
                      ? () {
                          Navigator.pop(context);
                          add(product);
                        }
                      : null,
                  child: const Text('أضف إلى السلة'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CartPage(
          cart: cart,
          products: products,
          total: total,
          onOrder: placeOrder,
          onChanged: () => setState(() {}),
        ),
      ),
    );
  }

  Future<void> placeOrder(
    String name,
    String phone,
    String address,
  ) async {
    final lines = cart.entries.map((entry) {
      final product = products.firstWhere(
        (item) => item.id == entry.key,
      );

      return '${product.name} × ${entry.value}';
    }).join('، ');

    await StoreDb.instance.saveOrder(
      name,
      phone,
      address,
      lines,
      total,
    );

    setState(() {
      cart.clear();
    });

    if (!mounted) return;

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تسجيل طلبك بنجاح')),
    );
  }
}

// =====================================================
// سلة المشتريات
// =====================================================

class CartPage extends StatefulWidget {
  final Map<int, int> cart;
  final List<Product> products;
  final double total;
  final Future<void> Function(String, String, String) onOrder;
  final VoidCallback onChanged;

  const CartPage({
    super.key,
    required this.cart,
    required this.products,
    required this.total,
    required this.onOrder,
    required this.onChanged,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();

  double get currentTotal {
    return widget.cart.entries.fold(0, (sum, entry) {
      final product = widget.products.firstWhere(
        (item) => item.id == entry.key,
      );
      return sum + product.finalPrice * entry.value;
    });
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('سلة المشتريات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.cart.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Text('السلة فارغة'),
              ),
            ),

          ...widget.cart.entries.map((entry) {
            final product = widget.products.firstWhere(
              (item) => item.id == entry.key,
            );

            return Card(
              child: ListTile(
                leading: const Icon(Icons.shopping_bag_outlined),
                title: Text(product.name),
                subtitle: Text(
                  '${product.finalPrice} × ${entry.value}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          if (entry.value > 1) {
                            widget.cart[entry.key] = entry.value - 1;
                          } else {
                            widget.cart.remove(entry.key);
                          }
                        });
                        widget.onChanged();
                      },
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('${entry.value}'),
                    IconButton(
                      onPressed: () {
                        if (entry.value >= product.stock) return;
                        setState(() {
                          widget.cart[entry.key] = entry.value + 1;
                        });
                        widget.onChanged();
                      },
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 16),

          Text(
            'المجموع: ${currentTotal.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'بيانات التوصيل',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          TextField(
            controller: name,
            decoration: const InputDecoration(
              labelText: 'الاسم الكامل',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 10),

          TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'رقم الهاتف',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 10),

          TextField(
            controller: address,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'العنوان بالتفصيل',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 14),

          const ListTile(
            leading: Icon(Icons.payments_outlined),
            title: Text('الدفع عند الاستلام'),
            subtitle: Text('تدفع قيمة الطلب عند وصوله إليك'),
          ),

          FilledButton(
            onPressed: widget.cart.isEmpty
                ? null
                : () {
                    if (name.text.trim().isEmpty ||
                        phone.text.trim().isEmpty ||
                        address.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('يرجى تعبئة جميع بيانات التوصيل'),
                        ),
                      );
                      return;
                    }

                    widget.onOrder(
                      name.text.trim(),
                      phone.text.trim(),
                      address.text.trim(),
                    );
                  },
            child: const Text('تأكيد الطلب'),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// لوحة الإدارة
// =====================================================

class AdminPage extends StatefulWidget {
  final VoidCallback onChanged;

  const AdminPage({
    super.key,
    required this.onChanged,
  });

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final name = TextEditingController();
  final brand = TextEditingController();
  final model = TextEditingController();
  final price = TextEditingController();
  final stock = TextEditingController();
  final discount = TextEditingController();
  final description = TextEditingController();
  final image = TextEditingController();
  final colors = TextEditingController();
  final sizes = TextEditingController();
  final newCategory = TextEditingController();

  List<Product> products = [];
  List<String> categories = [];
  List<Map<String, Object?>> orders = [];

  String? selectedCategory;
  int? editingId;

  @override
  void initState() {
    super.initState();
    loadAll();
  }

  Future<void> loadAll() async {
    final pList = await StoreDb.instance.products();
    final cList = await StoreDb.instance.categories();
    final oList = await StoreDb.instance.orders();

    if (!mounted) return;

    setState(() {
      products = pList;
      categories = cList;
      orders = oList;

      if (selectedCategory == null ||
          !categories.contains(selectedCategory)) {
        selectedCategory =
            categories.isNotEmpty ? categories.first : null;
      }
    });
  }

  @override
  void dispose() {
    name.dispose();
    brand.dispose();
    model.dispose();
    price.dispose();
    stock.dispose();
    discount.dispose();
    description.dispose();
    image.dispose();
    colors.dispose();
    sizes.dispose();
    newCategory.dispose();
    super.dispose();
  }

  Widget field(
    TextEditingController controller,
    String label, {
    bool number = false,
    int lines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        maxLines: lines,
        keyboardType: number
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  void clearForm() {
    name.clear();
    brand.clear();
    model.clear();
    price.clear();
    stock.clear();
    discount.clear();
    description.clear();
    image.clear();
    colors.clear();
    sizes.clear();
    editingId = null;
  }

  void editProduct(Product product) {
    setState(() {
      editingId = product.id;
      name.text = product.name;
      brand.text = product.brand;
      model.text = product.model;
      price.text = product.price.toString();
      stock.text = product.stock.toString();
      discount.text = product.discount.toString();
      description.text = product.description;
      image.text = product.image;
      colors.text = product.colors;
      sizes.text = product.sizes;
      selectedCategory = product.category;
    });

    showProductForm();
  }

  Future<void> saveProduct() async {
    final productPrice = double.tryParse(price.text.trim());
    final productStock = int.tryParse(stock.text.trim());
    final productDiscount =
        double.tryParse(discount.text.trim().isEmpty ? '0' : discount.text.trim());

    if (name.text.trim().isEmpty ||
        selectedCategory == null ||
        productPrice == null ||
        productStock == null ||
        productDiscount == null ||
        productPrice < 0 ||
        productStock < 0 ||
        productDiscount < 0 ||
        productDiscount > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تحقق من الاسم والقسم والسعر والكمية والخصم'),
        ),
      );
      return;
    }

    final product = Product(
      id: editingId,
      name: name.text.trim(),
      category: selectedCategory!,
      brand: brand.text.trim(),
      model: model.text.trim(),
      price: productPrice,
      stock: productStock,
      discount: productDiscount,
      description: description.text.trim(),
      image: image.text.trim(),
      colors: colors.text.trim(),
      sizes: sizes.text.trim(),
    );

    if (editingId == null) {
      await StoreDb.instance.addProduct(product);
    } else {
      await StoreDb.instance.updateProduct(product);
    }

    clearForm();

    if (!mounted) return;

    Navigator.pop(context);
    await loadAll();
    widget.onChanged();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ المنتج بنجاح')),
    );
  }

  void showProductForm() {
    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف قسماً أولاً')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text(
              editingId == null ? 'إضافة منتج جديد' : 'تعديل المنتج',
            ),
            content: SizedBox(
              width: 450,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    field(name, 'اسم المنتج'),
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'القسم',
                        border: OutlineInputBorder(),
                      ),
                      items: categories.map((c) {
                        return DropdownMenuItem(
                          value: c,
                          child: Text(c),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCategory = value;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    field(brand, 'الماركة'),
                    field(model, 'الموديل'),
                    field(price, 'السعر', number: true),
                    field(stock, 'الكمية المتوفرة', number: true),
                    field(discount, 'نسبة الخصم %', number: true),
                    field(colors, 'الألوان المتوفرة'),
                    field(sizes, 'المقاسات أو الأحجام'),
                    field(image, 'رابط صورة المنتج'),
                    field(description, 'وصف المنتج', lines: 3),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  clearForm();
                  Navigator.pop(dialogContext);
                },
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: saveProduct,
                child: const Text('حفظ'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> addNewCategory() async {
    final controller = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('إضافة قسم جديد'),
            content: TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'اسم القسم',
                border: OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () async {
                  final value = controller.text.trim();

                  if (value.isEmpty) return;

                  await StoreDb.instance.addCategory(value);

                  if (!mounted) return;

                  Navigator.pop(dialogContext);
                  await loadAll();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تمت إضافة القسم')),
                  );
                },
                child: const Text('إضافة'),
              ),
            ],
          ),
        );
      },
    );

    controller.dispose();
  }

  Future<void> removeProduct(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('حذف المنتج'),
          content: Text('هل تريد حذف ${product.name}؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || product.id == null) return;

    await StoreDb.instance.deleteProduct(product.id!);
    await loadAll();
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة متجر SOZ'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(icon: Icon(Icons.inventory_2), text: 'المنتجات'),
              Tab(icon: Icon(Icons.category), text: 'الأقسام'),
              Tab(icon: Icon(Icons.receipt_long), text: 'الطلبات'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            productsTab(),
            categoriesTab(),
            ordersTab(),
          ],
        ),
      ),
    );
  }

  Widget productsTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        FilledButton.icon(
          onPressed: showProductForm,
          icon: const Icon(Icons.add),
          label: const Text('إضافة منتج جديد'),
        ),
        const SizedBox(height: 12),
        Text('عدد المنتجات: ${products.length}'),
        const SizedBox(height: 8),
        ...products.map((product) {
          return Card(
            child: ListTile(
              leading: product.image.isNotEmpty
                  ? Image.network(
                      product.image,
                      width: 45,
                      height: 45,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return const Icon(Icons.shopping_bag);
                      },
                    )
                  : const Icon(Icons.shopping_bag),
              title: Text(product.name),
              subtitle: Text(
                '${product.category}\n'
                'السعر: ${product.finalPrice.toStringAsFixed(2)} | '
                'المخزون: ${product.stock}',
              ),
              isThreeLine: true,
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') editProduct(product);
                  if (value == 'delete') removeProduct(product);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text('تعديل'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('حذف'),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget categoriesTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        FilledButton.icon(
          onPressed: addNewCategory,
          icon: const Icon(Icons.add),
          label: const Text('إضافة قسم جديد'),
        ),
        const SizedBox(height: 12),
        Text('عدد الأقسام: ${categories.length}'),
        const SizedBox(height: 8),
        ...categories.map((category) {
          final amount = products
              .where((product) => product.category == category)
              .length;

          return Card(
            child: ListTile(
              leading: const Icon(Icons.category_outlined),
              title: Text(category),
              trailing: Text('$amount منتج'),
            ),
          );
        }),
      ],
    );
  }

  Widget ordersTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'الطلبات الواردة',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              onPressed: loadAll,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        if (orders.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text('لا توجد طلبات بعد'),
          ),
        ...orders.map((order) {
          return Card(
            child: ListTile(
              leading: const Icon(Icons.receipt_long),
              title: Text(
                '${order['customer']} - ${order['total']}',
              ),
              subtitle: Text(
                '${order['phone']}\n'
                '${order['address']}\n'
                '${order['items']}',
              ),
              isThreeLine: true,
              trailing: Text('${order['status']}'),
            ),
          );
        }),
      ],
    );
  }
}
