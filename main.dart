
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    runApp(const EasyShop());
  } catch (e, stackTrace) {
    debugPrint('Firebase initialization error: $e');
    debugPrint('$stackTrace');

    runApp(
      FirebaseErrorApp(error: e.toString()),
    );
  }
}

// --------------------------------------------------
// FIREBASE ERROR SCREEN
// --------------------------------------------------

class FirebaseErrorApp extends StatelessWidget {
  final String error;

  const FirebaseErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Firebase initialization failed:\n\n$error',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// PRODUCT MODEL
// --------------------------------------------------

class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final String category;
  final IconData icon;
  final Color color;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.icon,
    required this.color,
  });
}

// --------------------------------------------------
// SAMPLE PRODUCTS
// --------------------------------------------------

final List<Product> sampleProducts = [
  Product(
    id: 1,
    name: 'Smartphone',
    description: 'A modern smartphone with excellent performance.',
    price: 55000,
    category: 'Electronics',
    icon: Icons.phone_android,
    color: Colors.blue,
  ),
  Product(
    id: 2,
    name: 'Laptop',
    description: 'Powerful laptop for study, work and entertainment.',
    price: 125000,
    category: 'Electronics',
    icon: Icons.laptop,
    color: Colors.indigo,
  ),
  Product(
    id: 3,
    name: 'Headphones',
    description: 'Comfortable headphones with quality sound.',
    price: 4500,
    category: 'Accessories',
    icon: Icons.headphones,
    color: Colors.deepPurple,
  ),
  Product(
    id: 4,
    name: 'Smart Watch',
    description: 'A stylish watch with smart features.',
    price: 8500,
    category: 'Accessories',
    icon: Icons.watch,
    color: Colors.teal,
  ),
  Product(
    id: 5,
    name: 'Running Shoes',
    description: 'Comfortable shoes for everyday activities.',
    price: 6500,
    category: 'Fashion',
    icon: Icons.directions_run,
    color: Colors.orange,
  ),
  Product(
    id: 6,
    name: 'Backpack',
    description: 'A spacious backpack for school and travel.',
    price: 3200,
    category: 'Fashion',
    icon: Icons.backpack,
    color: Colors.brown,
  ),
];

// --------------------------------------------------
// MAIN APPLICATION
// --------------------------------------------------

class EasyShop extends StatefulWidget {
  const EasyShop({super.key});

  @override
  State<EasyShop> createState() => _EasyShopState();
}

class _EasyShopState extends State<EasyShop> {
  int selectedIndex = 0;

  // Product ID and quantity
  final Map<int, int> cart = {};

  void addToCart(Product product) {
    setState(() {
      cart[product.id] = (cart[product.id] ?? 0) + 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void removeFromCart(Product product) {
    setState(() {
      if (cart.containsKey(product.id)) {
        if (cart[product.id]! > 1) {
          cart[product.id] = cart[product.id]! - 1;
        } else {
          cart.remove(product.id);
        }
      }
    });
  }

  void deleteFromCart(Product product) {
    setState(() {
      cart.remove(product.id);
    });
  }

  int get totalItems {
    return cart.values.fold(0, (sum, quantity) => sum + quantity);
  }

  double get totalPrice {
    double total = 0;

    cart.forEach((productId, quantity) {
      final product = sampleProducts.firstWhere(
        (p) => p.id == productId,
      );

      total += product.price * quantity;
    });

    return total;
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        products: sampleProducts,
        onAddToCart: addToCart,
      ),
      CartScreen(
        cart: cart,
        totalPrice: totalPrice,
        onAdd: addToCart,
        onRemove: removeFromCart,
        onDelete: deleteFromCart,
      ),
      const ProfileScreen(),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EasyShop',
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              selectedIndex = index;
            });
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: totalItems > 0,
                label: Text('$totalItems'),
                child: const Icon(Icons.shopping_cart_outlined),
              ),
              selectedIcon: const Icon(Icons.shopping_cart),
              label: 'Cart',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// HOME SCREEN
// --------------------------------------------------

class HomeScreen extends StatelessWidget {
  final List<Product> products;
  final Function(Product) onAddToCart;

  const HomeScreen({
    super.key,
    required this.products,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'EasyShop',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome to EasyShop!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Find your favourite products.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Colors.deepPurple,
                    Colors.purpleAccent,
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Special Offers',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Discover products at great prices.',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Our Products',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: products.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.68,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final product = products[index];

                return ProductCard(
                  product: product,
                  onAddToCart: () => onAddToCart(product),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// PRODUCT CARD
// --------------------------------------------------

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetailsScreen(
                      product: product,
                      onAddToCart: onAddToCart,
                    ),
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                color: product.color.withOpacity(0.12),
                child: Icon(
                  product.icon,
                  size: 65,
                  color: product.color,
                ),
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
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Rs. ${product.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.deepPurple,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onAddToCart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Add to Cart'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// PRODUCT DETAILS SCREEN
// --------------------------------------------------

class ProductDetailsScreen extends StatelessWidget {
  final Product product;
  final VoidCallback onAddToCart;

  const ProductDetailsScreen({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: product.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  product.icon,
                  size: 130,
                  color: product.color,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              product.category,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Text(
              'Rs. ${product.price.toStringAsFixed(0)}',
              style: const TextStyle(
                fontSize: 22,
                color: Colors.deepPurple,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              product.description,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  onAddToCart();
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.shopping_cart),
                label: const Text('Add to Cart'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// CART SCREEN
// --------------------------------------------------

class CartScreen extends StatelessWidget {
  final Map<int, int> cart;
  final double totalPrice;
  final Function(Product) onAdd;
  final Function(Product) onRemove;
  final Function(Product) onDelete;

  const CartScreen({
    super.key,
    required this.cart,
    required this.totalPrice,
    required this.onAdd,
    required this.onRemove,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cartProducts = sampleProducts
        .where((product) => cart.containsKey(product.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: cartProducts.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Your cart is empty!',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text('Add some products to get started.'),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: cartProducts.length,
                    itemBuilder: (context, index) {
                      final product = cartProducts[index];
                      final quantity = cart[product.id]!;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Container(
                                width: 65,
                                height: 65,
                                decoration: BoxDecoration(
                                  color: product.color.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  product.icon,
                                  color: product.color,
                                  size: 35,
                                ),
                              ),
                              const SizedBox(width: 12),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'Rs. ${product.price.toStringAsFixed(0)}',
                                    ),
                                    Row(
                                      children: [
                                        IconButton(
                                          onPressed: () => onRemove(product),
                                          icon: const Icon(
                                            Icons.remove_circle_outline,
                                          ),
                                        ),
                                        Text('$quantity'),
                                        IconButton(
                                          onPressed: () => onAdd(product),
                                          icon: const Icon(
                                            Icons.add_circle_outline,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              IconButton(
                                onPressed: () => onDelete(product),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  color: Colors.white,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Amount:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Rs. ${totalPrice.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 20,
                              color: Colors.deepPurple,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Checkout will be available soon!',
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(15),
                          ),
                          child: const Text('Proceed to Checkout'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// --------------------------------------------------
// PROFILE SCREEN
// --------------------------------------------------


class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void openPage(BuildContext context, String title, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileDetailPage(
          title: title,
          child: page,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 20),

          const CircleAvatar(
            radius: 48,
            backgroundColor: Colors.deepPurple,
            child: Icon(
              Icons.person,
              size: 55,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 12),

          const Center(
            child: Text(
              'Welcome User',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const Center(
            child: Text(
              'Welcome to EasyShop',
              style: TextStyle(color: Colors.grey),
            ),
          ),

          const SizedBox(height: 30),

          // PERSONAL INFORMATION
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Personal Information'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              openPage(
                context,
                'Personal Information',
                const PersonalInformationPage(),
              );
            },
          ),

          const Divider(),

          // MY ORDERS
          ListTile(
            leading: const Icon(Icons.shopping_bag_outlined),
            title: const Text('My Orders'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              openPage(
                context,
                'My Orders',
                const OrdersPage(),
              );
            },
          ),

          const Divider(),

          // DELIVERY ADDRESS
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: const Text('Delivery Address'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              openPage(
                context,
                'Delivery Address',
                const DeliveryAddressPage(),
              );
            },
          ),

          const Divider(),

          // SETTINGS
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              openPage(
                context,
                'Settings',
                const SettingsPage(),
              );
            },
          ),

          const Divider(),

          // HELP AND SUPPORT
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help and Support'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              openPage(
                context,
                'Help and Support',
                const HelpSupportPage(),
              );
            },
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// COMMON PROFILE DETAIL PAGE
// --------------------------------------------------

class ProfileDetailPage extends StatelessWidget {
  final String title;
  final Widget child;

  const ProfileDetailPage({
    super.key,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: child,
    );
  }
}

// --------------------------------------------------
// PERSONAL INFORMATION PAGE
// --------------------------------------------------

class PersonalInformationPage extends StatefulWidget {
  const PersonalInformationPage({super.key});

  @override
  State<PersonalInformationPage> createState() =>
      _PersonalInformationPageState();
}

class _PersonalInformationPageState
    extends State<PersonalInformationPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Icon(
          Icons.account_circle,
          size: 90,
          color: Colors.deepPurple,
        ),
        const SizedBox(height: 20),

        TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Full Name',
            prefixIcon: Icon(Icons.person),
            border: OutlineInputBorder(),
          ),
        ),

        const SizedBox(height: 15),

        TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email Address',
            prefixIcon: Icon(Icons.email),
            border: OutlineInputBorder(),
          ),
        ),

        const SizedBox(height: 15),

        TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Phone Number',
            prefixIcon: Icon(Icons.phone),
            border: OutlineInputBorder(),
          ),
        ),

        const SizedBox(height: 25),

        ElevatedButton.icon(
          onPressed: () {
            if (nameController.text.trim().isEmpty ||
                emailController.text.trim().isEmpty ||
                phoneController.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please fill in all fields.'),
                ),
              );
              return;
            }

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Information updated for this session!',
                ),
              ),
            );
          },
          icon: const Icon(Icons.save),
          label: const Text('Save Information'),
        ),
      ],
    );
  }
}

// --------------------------------------------------
// MY ORDERS PAGE
// --------------------------------------------------

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 85,
              color: Colors.deepPurple,
            ),
            SizedBox(height: 20),
            Text(
              'My Orders',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'You have no orders yet.\n'
              'Your placed orders will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// DELIVERY ADDRESS PAGE
// --------------------------------------------------

class DeliveryAddressPage extends StatefulWidget {
  const DeliveryAddressPage({super.key});

  @override
  State<DeliveryAddressPage> createState() =>
      _DeliveryAddressPageState();
}

class _DeliveryAddressPageState extends State<DeliveryAddressPage> {
  final addressController = TextEditingController();

  String savedAddress = '';

  @override
  void dispose() {
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.location_on,
            color: Colors.deepPurple,
            size: 65,
          ),

          const SizedBox(height: 15),

          const Text(
            'Your Delivery Address',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          TextField(
            controller: addressController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Enter your complete delivery address',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.home),
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (addressController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter your address.'),
                    ),
                  );
                  return;
                }

                setState(() {
                  savedAddress = addressController.text.trim();
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Address saved for this session!'),
                  ),
                );
              },
              child: const Text('Save Address'),
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Saved Address:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Text(
            savedAddress.isEmpty
                ? 'No address saved yet.'
                : savedAddress,
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// SETTINGS PAGE
// --------------------------------------------------

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool notifications = true;
  bool darkMode = false;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(15),
      children: [
        const ListTile(
          leading: Icon(Icons.settings, color: Colors.deepPurple),
          title: Text(
            'Application Settings',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),

        SwitchListTile(
          secondary: const Icon(Icons.notifications),
          title: const Text('Notifications'),
          subtitle: const Text('Enable or disable notifications'),
          value: notifications,
          onChanged: (value) {
            setState(() {
              notifications = value;
            });
          },
        ),

        const Divider(),

        SwitchListTile(
          secondary: const Icon(Icons.dark_mode),
          title: const Text('Dark Mode'),
          subtitle: const Text('Change the dark mode preference'),
          value: darkMode,
          onChanged: (value) {
            setState(() {
              darkMode = value;
            });
          },
        ),

        const Divider(),

        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('About EasyShop'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('About EasyShop'),
                content: const Text(
                  'EasyShop is a Flutter-based e-commerce '
                  'application designed to make shopping '
                  'simple and convenient.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

// --------------------------------------------------
// HELP AND SUPPORT PAGE
// --------------------------------------------------

class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key});

  void showHelpDialog(
    BuildContext context,
    String title,
    String message,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(15),
      children: [
        const SizedBox(height: 20),

        const Icon(
          Icons.support_agent,
          size: 85,
          color: Colors.deepPurple,
        ),

        const SizedBox(height: 15),

        const Center(
          child: Text(
            'How can we help you?',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 25),

        ListTile(
          leading: const Icon(Icons.shopping_bag_outlined),
          title: const Text('How to place an order?'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () {
            showHelpDialog(
              context,
              'How to place an order?',
              'Explore products on the Home screen, '
              'add your favourite products to the cart, '
              'and review the total amount.',
            );
          },
        ),

        const Divider(),

        ListTile(
          leading: const Icon(Icons.payment),
          title: const Text('Payment Information'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () {
            showHelpDialog(
              context,
              'Payment Information',
              'Online payment functionality is not '
              'currently available in this version of EasyShop.',
            );
          },
        ),

        const Divider(),

        ListTile(
          leading: const Icon(Icons.local_shipping_outlined),
          title: const Text('Delivery Information'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () {
            showHelpDialog(
              context,
              'Delivery Information',
              'You can enter your delivery address '
              'through the Delivery Address section.',
            );
          },
        ),

        const Divider(),

        ListTile(
          leading: const Icon(Icons.contact_support_outlined),
          title: const Text('Contact Support'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () {
            showHelpDialog(
              context,
              'Contact Support',
              'Thank you for contacting EasyShop. '
              'Customer support contact integration '
              'will be added in a future update.',
            );
          },
        ),
      ],
    );
  }
}
