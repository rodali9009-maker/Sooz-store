import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

const ink = Color(0xFF25204A);
const gold = Color(0xFFFF7A59);
const goldDark = Color(0xFF6554C0);
const canvas = Color(0xFFF8F7FF);
const soft = Color(0xFFEDEBFF);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StoreDb.instance.database;
  runApp(const SozApp());
}

class SozApp extends StatelessWidget {
  const SozApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: gold,
      brightness: Brightness.light,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SOZ - المتجر الشامل',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: canvas,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: canvas,
          foregroundColor: ink,
          elevation: 0,
          centerTitle: false,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: ink,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 14,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFFECE8E0),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: gold,
              width: 1.4,
            ),
          ),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomePage(),
      ),
    );
  }
}

class Product {
  final int? id;
  final String name, category, description, image;
  final double price;
  final int stock;

  const Product({
    this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.image,
    required this.price,
    required this.stock,
  });

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'category': category,
    'description': description,
    'image': image,
    'price': price,
    'stock': stock,
  };

  factory Product.fromMap(Map<String, Object?> m) => Product(
    id: m['id'] as int?,
    name: m['name'] as String,
    category: m['category'] as String,
    description: m['description'] as String,
    image: (m['image'] as String?) ?? '',
    price: (m['price'] as num).toDouble(),
    stock: (m['stock'] as int?) ?? 0,
  );
}

class StoreDb {
  StoreDb._();

  static final instance = StoreDb._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;

    final dbPath = p.join(
      await getDatabasesPath(),
      'soz_store.db',
    );

    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE products(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, category TEXT, description TEXT, image TEXT, price REAL, stock INTEGER)',
        );

        await db.execute(
          'CREATE TABLE orders(id INTEGER PRIMARY KEY AUTOINCREMENT, customer TEXT, phone TEXT, address TEXT, items TEXT, total REAL, created_at TEXT, status TEXT)',
        );

        final samples = [
          {'name':'جاكيت رجالي شتوي','category':'ملابس رجالية','description':'جاكيت شتوي أنيق ومريح، مناسب للاستخدام اليومي.','image':'','price':29.0,'stock':12},
          {'name':'كنزة رجالية','category':'ملابس رجالية','description':'كنزة يومية بخامة مريحة ومظهر عصري.','image':'','price':19.0,'stock':20},
          {'name':'قميص رجالي','category':'ملابس رجالية','description':'قميص أنيق مناسب للعمل والخروج.','image':'','price':16.0,'stock':15},
          {'name':'بنطال رجالي','category':'ملابس رجالية','description':'بنطال عملي بتصميم عصري.','image':'','price':22.0,'stock':10},
          {'name':'فستان نسائي','category':'ملابس نسائية','description':'فستان أنيق مناسب للمناسبات والاستخدام اليومي.','image':'','price':28.0,'stock':8},
          {'name':'طقم أطفال','category':'ملابس أطفال','description':'طقم مريح للأطفال.','image':'','price':15.0,'stock':14},
          {'name':'حذاء رياضي','category':'أحذية','description':'حذاء عملي للاستخدام اليومي.','image':'','price':24.0,'stock':9},
          {'name':'حقيبة يد','category':'حقائب وإكسسوارات','description':'حقيبة أنيقة وعملية.','image':'','price':18.0,'stock':7},
          {'name':'سماعات لاسلكية','category':'إلكترونيات','description':'سماعات لاسلكية للاستخدام اليومي.','image':'','price':32.0,'stock':11},
          {'name':'مصباح مكتبي','category':'أدوات منزلية','description':'مصباح مناسب للمكتب والمنزل.','image':'','price':12.0,'stock':16},
          {'name':'طقم أواني مطبخ','category':'مطبخ وأدوات منزلية','description':'مجموعة أدوات عملية للمطبخ.','image':'','price':35.0,'stock':6},
          {'name':'كرسي منزلي','category':'أثاث وديكور','description':'كرسي بتصميم بسيط للمنزل.','image':'','price':45.0,'stock':4},
          {'name':'كريم عناية','category':'الجمال والعناية الشخصية','description':'منتج للعناية الشخصية.','image':'','price':10.0,'stock':18},
          {'name':'كرة قدم','category':'رياضة ولياقة','description':'كرة مناسبة للتمارين واللعب.','image':'','price':14.0,'stock':10},
          {'name':'لعبة أطفال تعليمية','category':'ألعاب وأطفال','description':'لعبة تعليمية ممتعة للأطفال.','image':'','price':13.0,'stock':12},
          {'name':'دفتر ملاحظات','category':'كتب وقرطاسية','description':'دفتر للاستخدام المدرسي والمكتبي.','image':'','price':4.0,'stock':30},
          {'name':'ساعة يد','category':'ساعات ومجوهرات','description':'ساعة يد بتصميم أنيق.','image':'','price':26.0,'stock':5},
          {'name':'مستلزمات سيارات','category':'مستلزمات السيارات','description':'إكسسوار عملي للسيارة.','image':'','price':17.0,'stock':8},
          {'name':'طعام حيوانات أليفة','category':'مستلزمات الحيوانات','description':'مستلزمات أساسية للحيوانات الأليفة.','image':'','price':9.0,'stock':20},
          {'name':'مواد غذائية متنوعة','category':'سوبرماركت ومواد غذائية','description':'منتجات غذائية للاستخدام اليومي.','image':'','price':8.0,'stock':25},
        ];

        for (final item in samples) {
          await db.insert('products', item);
        }
      },
    );

    return _db!;
  }

  Future<List<Product>> products() async {
    final rows = await (await database).query(
      'products',
      orderBy: 'id DESC',
    );

    return rows.map(Product.fromMap).toList();
  }

  Future<void> addProduct(Product x) async {
    await (await database).insert(
      'products',
      x.toMap()..remove('id'),
    );
  }

  Future<void> saveOrder(
    String customer,
    String phone,
    String address,
    String items,
    double total,
  ) async {
    await (await database).insert('orders', {
      'customer': customer,
      'phone': phone,
      'address': address,
      'items': items,
      'total': total,
      'created_at': DateTime.now().toIso8601String(),
      'status': 'جديد',
    });
  }

  Future<List<Map<String, Object?>>> orders() async =>
      (await database).query('orders', orderBy: 'id DESC');
}

IconData categoryIcon(String category) {
  if (category.contains('رجالية') ||
      category.contains('نسائية') ||
      category.contains('أطفال')) {
    return Icons.checkroom_rounded;
  }

  if (category.contains('أحذية')) return Icons.directions_run_rounded;
  if (category.contains('حقائب')) return Icons.shopping_bag_outlined;
  if (category.contains('إلكترونيات')) return Icons.headphones_rounded;
  if (category.contains('مطبخ')) return Icons.soup_kitchen_outlined;

  if (category.contains('منزل') ||
      category.contains('أثاث')) {
    return Icons.chair_alt_outlined;
  }

  if (category.contains('جمال')) return Icons.spa_outlined;
  if (category.contains('رياضة')) return Icons.sports_soccer_outlined;
  if (category.contains('ألعاب')) return Icons.toys_outlined;
  if (category.contains('كتب')) return Icons.menu_book_outlined;
  if (category.contains('ساعات')) return Icons.watch_outlined;
  if (category.contains('سيارات')) return Icons.directions_car_outlined;
  if (category.contains('حيوانات')) return Icons.pets_outlined;
  if (category.contains('سوبر')) return Icons.local_grocery_store_outlined;

  return Icons.category_outlined;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Product> products = [];
  final Map<int, int> cart = {};
  final Set<int> favorites = {};
  final searchController = TextEditingController();

  String category = 'الكل';
  String query = '';
  int tab = 0;
  bool loading = true;

  final categories = const [
    'الكل',
    'ملابس رجالية',
    'ملابس نسائية',
    'ملابس أطفال',
    'أحذية',
    'حقائب وإكسسوارات',
    'إلكترونيات',
    'أدوات منزلية',
    'مطبخ وأدوات منزلية',
    'أثاث وديكور',
    'الجمال والعناية الشخصية',
    'رياضة ولياقة',
    'ألعاب وأطفال',
    'كتب وقرطاسية',
    'ساعات ومجوهرات',
    'مستلزمات السيارات',
    'سوبرماركت ومواد غذائية',
    'مستلزمات الحيوانات',
  ];

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> load() async {
    final result = await StoreDb.instance.products();

    if (mounted) {
      setState(() {
        products = result;
        loading = false;
      });
    }
  }

  List<Product> get visible {
    Iterable<Product> list = products;

    if (tab == 2) {
      list = list.where((x) => favorites.contains(x.id));
    }

    if (category != 'الكل' && tab == 0) {
      list = list.where((x) => x.category == category);
    }

    if (query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();

      list = list.where(
        (x) =>
            x.name.toLowerCase().contains(q) ||
            x.category.toLowerCase().contains(q),
      );
    }

    return list.toList();
  }

  int get cartCount =>
      cart.values.fold(0, (a, b) => a + b);

  double get total => cart.entries.fold(0, (sum, e) {
    final matches = products.where((x) => x.id == e.key);

    return sum +
        (matches.isEmpty ? 0 : matches.first.price * e.value);
  });

  void add(Product product) {
    setState(() {
      cart[product.id!] = (cart[product.id!] ?? 0) + 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تمت إضافة المنتج إلى السلة'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 1),
      ),
    );
  }

  Future<void> openCart() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CartPage(
          cart: cart,
          products: products,
          onChanged: () => setState(() {}),
          onOrder: placeOrder,
        ),
      ),
    );

    if (mounted) setState(() {});
  }

  Future<void> placeOrder(
    String name,
    String phone,
    String address,
  ) async {
    final lines = cart.entries.map((e) {
      final item = products.firstWhere((x) => x.id == e.key);
      return '${item.name} × ${e.value}';
    }).join('، ');

    await StoreDb.instance.saveOrder(
      name,
      phone,
      address,
      lines,
      total,
    );

    setState(cart.clear);

    if (mounted) {
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تسجيل طلبك بنجاح'),
        ),
      );
    }
  }

  void openAdmin() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminPage(onChanged: load),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 18,
        title: const Text(
          'SOZ',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            color: ink,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'الإدارة',
            onPressed: openAdmin,
            icon: const Icon(
              Icons.manage_accounts_outlined,
              size: 25,
            ),
          ),
          IconButton(
            tooltip: 'السلة',
            onPressed: openCart,
            icon: _CartIcon(count: cartCount),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: load,
        child: tab == 4
            ? _AccountView(
                onAdmin: openAdmin,
                onOrders: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const OrdersPage(),
                    ),
                  );
                },
              )
            : CustomScrollView(
                slivers: [
                  if (tab == 0)
                    SliverToBoxAdapter(
                      child: _homeHeader(),
                    ),

                  if (tab == 2)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(18, 12, 18, 8),
                        child: Text(
                          'قائمة المفضلة',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: ink,
                          ),
                        ),
                      ),
                    ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        18, 8, 18, 12,
                      ),
                      child: _searchBox(),
                    ),
                  ),

                  if (tab == 0 || tab == 1)
                    SliverToBoxAdapter(
                      child: _categoryStrip(),
                    ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        18, 12, 18, 12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              tab == 2
                                  ? 'منتجاتك المفضلة'
                                  : category == 'الكل'
                                      ? 'اكتشف المنتجات'
                                      : category,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: ink,
                              ),
                            ),
                          ),
                          Text(
                            '${visible.length} منتج',
                            style: const TextStyle(
                              color: Colors.black45,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (loading)
                    const SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: gold,
                        ),
                      ),
                    ),

                  if (!loading && visible.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _emptyState(),
                    ),

                  if (!loading && visible.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        16, 0, 16, 24,
                      ),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _ProductCard(
                            product: visible[index],
                            favorite: favorites.contains(
                              visible[index].id,
                            ),
                            onFavorite: () => setState(() {
                              final id = visible[index].id!;

                              favorites.contains(id)
                                  ? favorites.remove(id)
                                  : favorites.add(id);
                            }),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProductPage(
                                    product: visible[index],
                                    favorite: favorites.contains(
                                      visible[index].id,
                                    ),
                                    onFavorite: () => setState(() {
                                      final id = visible[index].id!;

                                      favorites.contains(id)
                                          ? favorites.remove(id)
                                          : favorites.add(id);
                                    }),
                                    onAdd: () => add(visible[index]),
                                  ),
                                ),
                              );
                            },
                            onAdd: () => add(visible[index]),
                          ),
                          childCount: visible.length,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 13,
                          crossAxisSpacing: 13,
                          childAspectRatio: 0.60,
                        ),
                      ),
                    ),
                ],
              ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFF2E8D8),
        height: 68,
        onDestinationSelected: (value) {
          if (value == 3) {
            openCart();
            return;
          }

          setState(() {
            tab = value;
            category = 'الكل';
            query = '';
            searchController.clear();
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'الأقسام',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'المفضلة',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined),
            selectedIcon: Icon(Icons.shopping_bag_rounded),
            label: 'السلة',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }

  Widget _homeHeader() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 2, 18, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 178,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Color(0xFF5B4BDB),
                Color(0xFFFF7A59),
                Color(0xFFFFB84D),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: gold.withOpacity(.16),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                left: -12,
                bottom: -30,
                child: Icon(
                  Icons.shopping_bag_outlined,
                  size: 145,
                  color: Colors.white.withOpacity(.08),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'SOZ  |  المتجر الشامل',
                    style: TextStyle(
                      color: Color(0xFFF2D6A9),
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'كل ما تحبه،\nفي مكان واحد',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      height: 1.18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    'تسوّق أذكى واكتشف الجديد كل يوم',
                    style: TextStyle(
                      color: Colors.white.withOpacity(.82),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _QuickBenefit(
              icon: Icons.local_shipping_outlined,
              title: 'تسوّق بسهولة',
            ),
            const SizedBox(width: 8),
            _QuickBenefit(
              icon: Icons.verified_outlined,
              title: 'اختيارات متنوعة',
            ),
            const SizedBox(width: 8),
            _QuickBenefit(
              icon: Icons.payments_outlined,
              title: 'الدفع عند الاستلام',
            ),
          ],
        ),
      ],
    ),
  );

  Widget _searchBox() => TextField(
    controller: searchController,
    onChanged: (value) => setState(() => query = value),
    decoration: InputDecoration(
      hintText: 'ابحث عن منتج أو قسم...',
      hintStyle: const TextStyle(
        color: Colors.black38,
        fontSize: 14,
      ),
      prefixIcon: const Icon(
        Icons.search_rounded,
        color: goldDark,
      ),
      suffixIcon: query.isEmpty
          ? null
          : IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                searchController.clear();
                setState(() => query = '');
              },
            ),
      filled: true,
      fillColor: Colors.white,
    ),
  );

  Widget _categoryStrip() => SizedBox(
    height: 102,
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      scrollDirection: Axis.horizontal,
      itemCount: categories.length,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (context, index) {
        final c = categories[index];
        final selected = category == c;

        return GestureDetector(
          onTap: () => setState(() => category = c),
          child: SizedBox(
            width: 76,
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFFEDEBFF)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(
                      color: selected
                          ? const Color(0xFF6554C0)
                          : const Color(0xFFE9E5F5),
                    ),
                  ),
                  child: Icon(
                    c == 'الكل'
                        ? Icons.apps_rounded
                        : categoryIcon(c),
                    color: selected
                        ? const Color(0xFF6554C0)
                        : goldDark,
                    size: 25,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  c,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: selected
                        ? FontWeight.w800
                        : FontWeight.w500,
                    color: selected ? ink : Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );

  Widget _emptyState() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          tab == 2
              ? Icons.favorite_border
              : Icons.search_off_rounded,
          size: 55,
          color: Colors.black26,
        ),
        const SizedBox(height: 12),
        Text(
          tab == 2
              ? 'لم تضف منتجات إلى المفضلة بعد'
              : 'لا توجد منتجات مطابقة',
          style: const TextStyle(color: Colors.black54),
        ),
      ],
    ),
  );
}

class _CartIcon extends StatelessWidget {
  final int count;

  const _CartIcon({required this.count});

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      const Icon(
        Icons.shopping_bag_outlined,
        size: 25,
      ),
      if (count > 0)
        Positioned(
          left: -7,
          top: -7,
          child: Container(
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(
              minWidth: 18,
              minHeight: 18,
            ),
            decoration: const BoxDecoration(
              color: goldDark,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$count',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
    ],
  );
}

class _QuickBenefit extends StatelessWidget {
  final IconData icon;
  final String title;

  const _QuickBenefit({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(
        vertical: 10,
        horizontal: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xFFF0ECE5),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: goldDark, size: 19),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 9,
              color: ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final bool favorite;
  final VoidCallback onFavorite, onTap, onAdd;

  const _ProductCard({
    required this.product,
    required this.favorite,
    required this.onFavorite,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(19),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: ProductArtwork(product: product),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Material(
                    color: Colors.white.withOpacity(.94),
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: onFavorite,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        favorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: favorite
                            ? Colors.redAccent
                            : ink,
                        size: 19,
                      ),
                    ),
                  ),
                ),
                if (product.stock <= 5)
                  Positioned(
                    right: 8,
                    top: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: ink,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'كمية محدودة',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.price.toStringAsFixed(2),
                        style: const TextStyle(
                          color: goldDark,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFE5AD43),
                      size: 15,
                    ),
                    const Text(
                      'جديد',
                      style: TextStyle(
                        fontSize: 9,
                        color: Colors.black45,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 34,
                  child: FilledButton(
                    onPressed: onAdd,
                    style: FilledButton.styleFrom(
                      backgroundColor: ink,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'أضف إلى السلة',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class ProductArtwork extends StatelessWidget {
  final Product product;

  const ProductArtwork({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFF0E8),
            Color(0xFFE9E7FF),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.72),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Icon(
                categoryIcon(product.category),
                size: 42,
                color: const Color(0xFF6554C0),
              ),
            ),
            const SizedBox(height: 9),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                product.category,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF8A765B),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductPage extends StatelessWidget {
  final Product product;
  final bool favorite;
  final VoidCallback onFavorite, onAdd;

  const ProductPage({
    super.key,
    required this.product,
    required this.favorite,
    required this.onFavorite,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل المنتج'),
        actions: [
          IconButton(
            onPressed: onFavorite,
            icon: Icon(
              favorite
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: favorite ? Colors.red : ink,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: SizedBox(
              height: 310,
              child: ProductArtwork(product: product),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            product.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: ink,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            product.price.toStringAsFixed(2),
            style: const TextStyle(
              fontSize: 24,
              color: goldDark,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'وصف المنتج',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            product.description.isEmpty
                ? 'لا يوجد وصف إضافي لهذا المنتج.'
                : product.description,
            style: const TextStyle(
              height: 1.7,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                color: goldDark,
              ),
              const SizedBox(width: 8),
              Text('المتوفر: ${product.stock} قطعة'),
            ],
          ),
          const SizedBox(height: 25),
          FilledButton.icon(
            onPressed: product.stock <= 0
                ? null
                : () {
                    onAdd();
                    Navigator.pop(context);
                  },
            icon: const Icon(Icons.shopping_bag_outlined),
            label: const Text('أضف إلى السلة'),
          ),
        ],
      ),
    ),
  );
}

class CartPage extends StatefulWidget {
  final Map<int, int> cart;
  final List<Product> products;
  final VoidCallback onChanged;
  final Future<void> Function(String, String, String) onOrder;

  const CartPage({
    super.key,
    required this.cart,
    required this.products,
    required this.onChanged,
    required this.onOrder,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  double get total => widget.cart.entries.fold(0, (sum, e) {
    final item = widget.products.firstWhere(
      (x) => x.id == e.key,
    );

    return sum + item.price * e.value;
  });

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('سلة المشتريات')),
      body: widget.cart.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 65,
                    color: Colors.black26,
                  ),
                  SizedBox(height: 12),
                  Text('سلتك فارغة حالياً'),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...widget.cart.entries.map((entry) {
                  final item = widget.products.firstWhere(
                    (x) => x.id == entry.key,
                  );

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 70,
                            height: 70,
                            child: ProductArtwork(product: item),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                item.price.toStringAsFixed(2),
                                style: const TextStyle(
                                  color: goldDark,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        if (entry.value <= 1) {
                                          widget.cart.remove(entry.key);
                                        } else {
                                          widget.cart[entry.key] =
                                              entry.value - 1;
                                        }
                                      });

                                      widget.onChanged();
                                    },
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                    ),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  Text(
                                    '${entry.value}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        widget.cart[entry.key] =
                                            entry.value + 1;
                                      });

                                      widget.onChanged();
                                    },
                                    icon: const Icon(
                                      Icons.add_circle_outline,
                                    ),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Text(
                          (item.price * entry.value).toStringAsFixed(2),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'الإجمالي',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        total.toStringAsFixed(2),
                        style: const TextStyle(
                          fontSize: 21,
                          color: goldDark,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'بيانات التوصيل',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: 'الاسم الكامل',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'رقم الهاتف',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: address,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'العنوان بالتفصيل',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.payments_outlined,
                    color: goldDark,
                  ),
                  title: Text('الدفع عند الاستلام'),
                  subtitle: Text(
                    'تدفع قيمة الطلب عند وصوله إليك',
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () {
                    if (name.text.trim().isEmpty ||
                        phone.text.trim().isEmpty ||
                        address.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'يرجى تعبئة جميع بيانات التوصيل',
                          ),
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
    ),
  );
}

class _AccountView extends StatelessWidget {
  final VoidCallback onAdmin, onOrders;

  const _AccountView({
    required this.onAdmin,
    required this.onOrders,
  });

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: ink,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Color(0xFF594936),
              child: Icon(
                Icons.person_outline,
                color: Colors.white,
                size: 30,
              ),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'مرحباً بك في SOZ',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'تسوّقك يبدأ من هنا',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      _AccountTile(
        icon: Icons.receipt_long_outlined,
        title: 'طلباتي',
        subtitle: 'عرض الطلبات المسجلة على هذا الجهاز',
        onTap: onOrders,
      ),
      _AccountTile(
        icon: Icons.admin_panel_settings_outlined,
        title: 'إدارة المتجر',
        subtitle: 'إضافة المنتجات ومراجعة الطلبات',
        onTap: onAdmin,
      ),
      const SizedBox(height: 20),
      const Center(
        child: Text(
          'SOZ • المتجر الشامل',
          style: TextStyle(
            color: Colors.black38,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

class _AccountTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;

  const _AccountTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(
        color: Color(0xFFF0ECE5),
      ),
    ),
    child: ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: soft,
        child: Icon(icon, color: goldDark),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11),
      ),
      trailing: const Icon(Icons.chevron_left),
    ),
  );
}

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  List<Map<String, Object?>> orders = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final value = await StoreDb.instance.orders();

    if (mounted) {
      setState(() => orders = value);
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('طلباتي')),
      body: orders.isEmpty
          ? const Center(
              child: Text('لا توجد طلبات مسجلة بعد'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final o = orders[index];

                return Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: soft,
                      child: Icon(
                        Icons.receipt_long,
                        color: goldDark,
                      ),
                    ),
                    title: Text(
                      'طلب رقم ${o['id']} • ${o['total']}',
                    ),
                    subtitle: Text(
                      '${o['created_at']}\n${o['items']}',
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
    ),
  );
}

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
  final category = TextEditingController();
  final price = TextEditingController();
  final stock = TextEditingController();
  final description = TextEditingController();

  List<Map<String, Object?>> orders = [];

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  @override
  void dispose() {
    name.dispose();
    category.dispose();
    price.dispose();
    stock.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> loadOrders() async {
    final result = await StoreDb.instance.orders();

    if (mounted) {
      setState(() => orders = result);
    }
  }

  Widget field(
    TextEditingController controller,
    String label, {
    bool number = false,
    int lines = 1,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: controller,
          maxLines: lines,
          keyboardType: number
              ? const TextInputType.numberWithOptions(
                  decimal: true,
                )
              : TextInputType.text,
          decoration: InputDecoration(labelText: label),
        ),
      );

  Future<void> add() async {
    final value = double.tryParse(price.text.trim());
    final quantity = int.tryParse(stock.text.trim());

    if (name.text.trim().isEmpty ||
        category.text.trim().isEmpty ||
        value == null ||
        quantity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'أدخل الاسم والقسم والسعر والكمية بشكل صحيح',
          ),
        ),
      );

      return;
    }

    await StoreDb.instance.addProduct(
      Product(
        name: name.text.trim(),
        category: category.text.trim(),
        price: value,
        stock: quantity,
        description: description.text.trim(),
        image: '',
      ),
    );

    name.clear();
    category.clear();
    price.clear();
    stock.clear();
    description.clear();

    widget.onChanged();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حفظ المنتج')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('إدارة متجر SOZ')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ink,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'لوحة إدارة المتجر',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 20,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'إضافة منتج جديد',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          field(name, 'اسم المنتج'),
          field(category, 'القسم (مثلاً إلكترونيات)'),
          field(price, 'السعر', number: true),
          field(stock, 'الكمية المتوفرة', number: true),
          field(description, 'وصف المنتج', lines: 3),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: add,
              icon: const Icon(Icons.add),
              label: const Text('حفظ المنتج'),
            ),
          ),
          const Divider(height: 35),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'الطلبات الواردة',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              IconButton(
                onPressed: loadOrders,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (orders.isEmpty)
            const Text('لا توجد طلبات بعد'),
          ...orders.map(
            (o) => Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(
                  Icons.receipt_long,
                  color: goldDark,
                ),
                title: Text(
                  '${o['customer']} • ${o['total']}',
                ),
                subtitle: Text(
                  '${o['phone']}\n${o['address']}\n${o['items']}',
                ),
                isThreeLine: true,
                trailing: Text('${o['status']}'),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
