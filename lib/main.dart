import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StoreDb.instance.database;
  runApp(const SozApp());
}

class SozApp extends StatelessWidget {
  const SozApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'SOZ - المتجر الشامل',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB88746)), useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF8F6F2)),
    home: const Directionality(textDirection: TextDirection.rtl, child: HomePage()),
  );
}

class Product {
  final int? id; final String name, category, description, image; final double price; final int stock;
  const Product({this.id, required this.name, required this.category, required this.description, required this.image, required this.price, required this.stock});
  Map<String, Object?> toMap() => {'id': id, 'name': name, 'category': category, 'description': description, 'image': image, 'price': price, 'stock': stock};
  factory Product.fromMap(Map<String, Object?> m) => Product(id: m['id'] as int?, name: m['name'] as String, category: m['category'] as String, description: m['description'] as String, image: m['image'] as String, price: (m['price'] as num).toDouble(), stock: m['stock'] as int);
}

class StoreDb {
  StoreDb._(); static final instance = StoreDb._(); Database? _db;
  Future<Database> get database async {
    if (_db != null) return _db!;
    final path = p.join(await getDatabasesPath(), 'soz_store.db');
    _db = await openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('CREATE TABLE products(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, category TEXT, description TEXT, image TEXT, price REAL, stock INTEGER)');
      await db.execute('CREATE TABLE orders(id INTEGER PRIMARY KEY AUTOINCREMENT, customer TEXT, phone TEXT, address TEXT, items TEXT, total REAL, created_at TEXT, status TEXT)');
      final samples = [
        {'name':'جاكيت رجالي شتوي','category':'ملابس رجالية','description':'جاكيت شتوي أنيق ومريح. اختر المقاس المناسب عند الطلب.','image':'','price':29.0,'stock':12},
        {'name':'كنزة رجالية','category':'ملابس رجالية','description':'كنزة يومية بخامة مريحة ومظهر عصري.','image':'','price':19.0,'stock':20},
        {'name':'قميص رجالي','category':'ملابس رجالية','description':'قميص أنيق مناسب للاستخدام اليومي.','image':'','price':16.0,'stock':15},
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
      for (final item in samples) { await db.insert('products', item); }
    });
    return _db!;
  }
  Future<List<Product>> products() async { final rows = await (await database).query('products', orderBy: 'id DESC'); return rows.map(Product.fromMap).toList(); }
  Future<void> addProduct(Product x) async { await (await database).insert('products', x.toMap()..remove('id')); }
  Future<void> saveOrder(String customer, String phone, String address, String items, double total) async {
    final db = await database;
    await db.insert('orders', {'customer':customer,'phone':phone,'address':address,'items':items,'total':total,'created_at':DateTime.now().toIso8601String(),'status':'جديد'});
  }
  Future<List<Map<String,Object?>>> orders() async => (await database).query('orders', orderBy:'id DESC');
}

class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState()=>_HomePageState(); }
class _HomePageState extends State<HomePage> {
  List<Product> products=[]; final Map<int,int> cart={}; String category='الكل';
  final categories=['الكل','ملابس رجالية','ملابس نسائية','ملابس أطفال','أحذية','حقائب وإكسسوارات','إلكترونيات','أدوات منزلية','مطبخ وأدوات منزلية','أثاث وديكور','الجمال والعناية الشخصية','رياضة ولياقة','ألعاب وأطفال','كتب وقرطاسية','ساعات ومجوهرات','مستلزمات السيارات','سوبرماركت ومواد غذائية','مستلزمات الحيوانات'];
  @override void initState(){super.initState(); load();}
  Future<void> load() async { final x=await StoreDb.instance.products(); if(mounted)setState(()=>products=x); }
  List<Product> get visible => category=='الكل'?products:products.where((e)=>e.category==category).toList();
  int get count=>cart.values.fold(0,(a,b)=>a+b);
  double get total=>cart.entries.fold(0,(s,e){final matches=products.where((x)=>x.id==e.key); final item=matches.isEmpty?null:matches.first; return s+(item?.price??0)*e.value;});
  void add(Product p){setState(()=>cart[p.id!]=(cart[p.id!]??0)+1); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تمت إضافة المنتج إلى السلة')));}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(backgroundColor:Colors.white,title:const Text('SOZ',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:2)),centerTitle:true,actions:[IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AdminPage(onChanged:load))),icon:const Icon(Icons.admin_panel_settings_outlined)),Stack(children:[IconButton(onPressed:openCart,icon:const Icon(Icons.shopping_bag_outlined)),if(count>0)Positioned(left:5,top:4,child:CircleAvatar(radius:9,backgroundColor:Colors.red,child:Text('$count',style:const TextStyle(fontSize:10,color:Colors.white))))])]),
    body:RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(16),children:[
      Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:const LinearGradient(colors:[Color(0xFF29231D),Color(0xFF80613D)])),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('SOZ - متجر شامل',style:TextStyle(color:Color(0xFFE7C18A),fontWeight:FontWeight.bold,letterSpacing:2)),SizedBox(height:10),Text('أناقتك تبدأ من هنا',style:TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.bold)),SizedBox(height:6),Text('كل ما تحتاجه من منتجات وأقسام متنوعة في مكان واحد',style:TextStyle(color:Colors.white70))]),),
      const SizedBox(height:20),const Text('الأقسام',style:TextStyle(fontWeight:FontWeight.bold,fontSize:18)),const SizedBox(height:10),SizedBox(height:42,child:ListView(scrollDirection:Axis.horizontal,children:categories.map((c)=>Padding(padding:const EdgeInsets.only(left:8),child:ChoiceChip(label:Text(c),selected:category==c,onSelected:(_)=>setState(()=>category=c))).toList())),
      const SizedBox(height:18),Row(children:[const Expanded(child:Text('أحدث المنتجات',style:TextStyle(fontWeight:FontWeight.bold,fontSize:18))),Text('${visible.length} منتجات',style:const TextStyle(color:Colors.grey))]),const SizedBox(height:12),
      if(visible.isEmpty) const Padding(padding:EdgeInsets.all(30),child:Center(child:Text('لا توجد منتجات في هذا القسم'))),
      GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),itemCount:visible.length,gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,childAspectRatio:.68,crossAxisSpacing:12,mainAxisSpacing:12),itemBuilder:(context,i){final x=visible[i];return InkWell(onTap:()=>showProduct(x),child:Container(decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16)),clipBehavior:Clip.antiAlias,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Expanded(child:Container(color:const Color(0xFFF0ECE5),child:const Icon(Icons.checkroom,size:65,color:Color(0xFF9A815F)))),Padding(padding:const EdgeInsets.all(10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(x.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:4),Text('${x.price.toStringAsFixed(2)}',style:const TextStyle(color:Color(0xFF9A682E),fontWeight:FontWeight.bold)),const SizedBox(height:6),SizedBox(width:double.infinity,child:FilledButton(onPressed:()=>add(x),child:const Text('أضف إلى السلة')))]))])));}),
    ])),
  );
  void showProduct(Product x)=>showModalBottomSheet(context:context,showDragHandle:true,builder:(_)=>Directionality(textDirection:TextDirection.rtl,child:Padding(padding:const EdgeInsets.all(22),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[const Icon(Icons.checkroom,size:70,color:Color(0xFF9A815F)),Text(x.name,style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),Text(x.description),Text('السعر: ${x.price.toStringAsFixed(2)}',style:const TextStyle(fontWeight:FontWeight.bold)),Text('المتوفر: ${x.stock}'),const SizedBox(height:12),FilledButton(onPressed:(){Navigator.pop(context);add(x);},child:const Text('أضف إلى السلة'))]))));
  void openCart()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>CartPage(cart:cart,products:products,total:total,onOrder:placeOrder)));
  Future<void> placeOrder(String name,String phone,String address) async {final lines=cart.entries.map((e){final p=products.firstWhere((x)=>x.id==e.key);return '${p.name} × ${e.value}';}).join('، ');await StoreDb.instance.saveOrder(name,phone,address,lines,total);setState(()=>cart.clear());if(mounted){Navigator.pop(context);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم تسجيل طلبك بنجاح')));}}
}

class CartPage extends StatefulWidget {final Map<int,int> cart;final List<Product> products;final double total;final Future<void> Function(String,String,String) onOrder;const CartPage({super.key,required this.cart,required this.products,required this.total,required this.onOrder});@override State<CartPage> createState()=>_CartPageState();}
class _CartPageState extends State<CartPage>{final name=TextEditingController(),phone=TextEditingController(),address=TextEditingController();@override void dispose(){name.dispose();phone.dispose();address.dispose();super.dispose();}
@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('سلة المشتريات')),body:ListView(padding:const EdgeInsets.all(16),children:[if(widget.cart.isEmpty)const Center(child:Padding(padding:EdgeInsets.all(40),child:Text('السلة فارغة'))),...widget.cart.entries.map((e){final x=widget.products.firstWhere((p)=>p.id==e.key);return Card(child:ListTile(leading:const Icon(Icons.checkroom),title:Text(x.name),subtitle:Text('${x.price} × ${e.value}'),trailing:Text((x.price*e.value).toStringAsFixed(2))));}),const SizedBox(height:16),Text('المجموع: ${widget.total.toStringAsFixed(2)}',style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),const SizedBox(height:18),const Text('بيانات التوصيل',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(height:8),TextField(controller:name,decoration:const InputDecoration(labelText:'الاسم الكامل',border:OutlineInputBorder())),const SizedBox(height:10),TextField(controller:phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'رقم الهاتف',border:OutlineInputBorder())),const SizedBox(height:10),TextField(controller:address,maxLines:2,decoration:const InputDecoration(labelText:'العنوان بالتفصيل',border:OutlineInputBorder())),const SizedBox(height:14),const ListTile(leading:Icon(Icons.payments_outlined),title:Text('الدفع عند الاستلام'),subtitle:Text('تدفع قيمة الطلب عند وصوله إليك')),FilledButton(onPressed:widget.cart.isEmpty?null:(){if(name.text.trim().isEmpty||phone.text.trim().isEmpty||address.text.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('يرجى تعبئة جميع بيانات التوصيل')));return;}widget.onOrder(name.text.trim(),phone.text.trim(),address.text.trim());},child:const Text('تأكيد الطلب'))]));}

class AdminPage extends StatefulWidget {
  final VoidCallback onChanged;

  const AdminPage({super.key, required this.onChanged});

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

  Future<void> loadOrders() async {
    final x = await StoreDb.instance.orders();
    if (mounted) {
      setState(() => orders = x);
    }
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

  Widget field(TextEditingController c, String label,
      {bool number = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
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

  Future<void> add() async {
    final p = double.tryParse(price.text);
    final s = int.tryParse(stock.text);

    if (name.text.trim().isEmpty ||
        category.text.trim().isEmpty ||
        p == null ||
        s == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('أدخل الاسم والقسم والسعر والكمية بشكل صحيح'),
        ),
      );
      return;
    }

    await StoreDb.instance.addProduct(
      Product(
        name: name.text.trim(),
        category: category.text.trim(),
        price: p,
        stock: s,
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة متجر SOZ الشامل'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'إضافة منتج جديد',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          field(name, 'اسم المنتج'),
          field(category, 'القسم'),
          field(price, 'السعر', number: true),
          field(stock, 'الكمية المتوفرة', number: true),
          field(description, 'وصف المنتج'),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: add,
            child: const Text('حفظ المنتج'),
          ),
          const Divider(height: 32),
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
                onPressed: loadOrders,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (orders.isEmpty) const Text('لا توجد طلبات بعد'),
          ...orders.map(
            (o) => Card(
              child: ListTile(
                leading: const Icon(Icons.receipt_long),
                title: Text('${o['customer']} - ${o['total']}'),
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
    );
  }
}
