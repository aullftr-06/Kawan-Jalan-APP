import 'package:flutter/material.dart';

// =========================================================================
// 1. DATA LAYER (User Database & Ticket Model) - FIXED LOGIC
// =========================================================================
class UserDatabase {
  static final List<Map<String, String>> registeredUsers = [
    {
      'email': 'user@gmail.com',
      'password': 'password123',
      'name': 'Penjelajah Kawan',
      'phone': '+62 812-3456-7890',
    }
  ];

  static Map<String, String>? currentUser;

  static bool login(String email, String password) {
    // Normalisasi input untuk menghindari whitespace / capitalization error
    String targetEmail = email.toLowerCase().trim();
    String targetPassword = password.trim();

    for (var user in registeredUsers) {
      if (user['email']!.toLowerCase().trim() == targetEmail &&
          user['password'] == targetPassword) {
        currentUser = user;
        return true;
      }
    }
    return false;
  }

  static bool register(String name, String email, String password) {
    String targetEmail = email.toLowerCase().trim();
    String targetPassword = password.trim();

    for (var user in registeredUsers) {
      if (user['email']!.toLowerCase().trim() == targetEmail) return false;
    }

    registeredUsers.add({
      'email': targetEmail,
      'password': targetPassword,
      'name': name,
      'phone': '-',
    });
    return true;
  }

  static bool resetPassword(String email, String newPassword) {
    String targetEmail = email.toLowerCase().trim();
    for (var user in registeredUsers) {
      if (user['email']!.toLowerCase().trim() == targetEmail) {
        user['password'] = newPassword.trim();
        return true;
      }
    }
    return false;
  }

  static void updateProfile(String name, String email, String phone) {
    if (currentUser != null) {
      String oldEmail = currentUser!['email']!;

      currentUser!['name'] = name;
      currentUser!['email'] = email.toLowerCase().trim();
      currentUser!['phone'] = phone;

      for (var user in registeredUsers) {
        if (user['email']!.toLowerCase().trim() ==
            oldEmail.toLowerCase().trim()) {
          user['name'] = name;
          user['email'] = email.toLowerCase().trim();
          user['phone'] = phone;
          break;
        }
      }
    }
  }
}

class TicketModel {
  final String id;
  final String destination;
  final String date;
  final String status;

  TicketModel({
    required this.id,
    required this.destination,
    required this.date,
    this.status = "Mendatang",
  });
}

// =========================================================================
// 2. MAIN ENTRYPOINT
// =========================================================================
void main() {
  runApp(const KawanJalanApp());
}

class KawanJalanApp extends StatelessWidget {
  const KawanJalanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kawan Jalan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF141D26),
        textTheme: ThemeData.dark().textTheme,
      ),
      home: const LoginScreen(),
    );
  }
}

// =========================================================================
// 3. SCREENS - LOGIN SCREEN - FIXED OVERWRITE BUG
// =========================================================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _handleLogin() {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Email dan Password tidak boleh kosong!'),
            backgroundColor: Colors.orangeAccent),
      );
      return;
    }

    if (password.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Password harus memiliki minimal 8 karakter!'),
            backgroundColor: Colors.orangeAccent),
      );
      return;
    }

    if (UserDatabase.login(email, password)) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Email atau Password salah! Periksa kembali data Anda.'),
            backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("KAWAN ",
                      style: TextStyle(
                          color: Colors.lightGreenAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 32)),
                  Text("JALAN",
                      style: TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                          fontSize: 32)),
                ],
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: 'Password (Min. 8 Karakter)',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const ForgotPasswordScreen())),
                  child: const Text('Lupa Password?',
                      style: TextStyle(color: Colors.blueAccent)),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _handleLogin,
                style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.blueAccent),
                child: const Text('Masuk',
                    style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Belum punya akun? '),
                  GestureDetector(
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const RegisterScreen())),
                    child: const Text('Daftar di sini',
                        style: TextStyle(
                            color: Colors.blueAccent,
                            fontWeight: FontWeight.bold)),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

// =========================================================================
// 4. SCREENS - REGISTER SCREEN
// =========================================================================
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _handleRegister() {
    String name = _nameController.text.trim();
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Semua field harus diisi!')));
      return;
    }

    if (password.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Pendaftaran gagal! Password minimal 8 karakter.'),
            backgroundColor: Colors.orangeAccent),
      );
      return;
    }

    if (UserDatabase.register(name, email, password)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Registrasi Berhasil! Silakan Login.'),
          backgroundColor: Colors.green));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Email sudah terdaftar!'),
          backgroundColor: Colors.redAccent));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Daftar Akun'),
          backgroundColor: Colors.transparent,
          elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                  labelText: 'Password (Min. 8 Karakter)',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _handleRegister,
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blueAccent),
              child:
                  const Text('Daftar', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// 5. SCREENS - FORGOT PASSWORD SCREEN
// =========================================================================
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _newPasswordController = TextEditingController();

  void _handleOriginalReset() {
    String email = _emailController.text.trim();
    String newPass = _newPasswordController.text.trim();

    if (newPass.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Password baru minimal harus 8 karakter!'),
          backgroundColor: Colors.orangeAccent));
      return;
    }

    if (UserDatabase.resetPassword(email, newPass)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Password berhasil diperbarui!'),
          backgroundColor: Colors.green));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Email tidak ditemukan!'),
          backgroundColor: Colors.redAccent));
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Pulihkan Password'),
          backgroundColor: Colors.transparent,
          elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                  labelText: 'Masukkan Email Anda',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                  labelText: 'Password Baru (Min. 8 Karakter)',
                  prefixIcon: Icon(Icons.lock_reset),
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _handleOriginalReset,
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blueAccent),
              child: const Text('Reset Password',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// 6. SCREENS - HOME SCREEN (MAIN HOLDER)
// =========================================================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final List<Map<String, String>> _favoriteList = [];
  final List<TicketModel> _myTickets = [];
  final List<String> _notifications = [];

  final Map<String, List<Map<String, dynamic>>> _destinationReviews = {
    'Kawah Putih Ciwidey': [
      {
        'user': 'Rian',
        'rating': 5,
        'comment': 'Udaranya dingin banget sejuk, pemandangannya mistis keren!'
      }
    ],
    'Curug Cikuluwung': [
      {
        'user': 'Siti',
        'rating': 4,
        'comment':
            'Airnya jernih toska, jalurnya lumayan menantang olahraga kaki.'
      }
    ]
  };

  void _toggleFavorite(String name, String loc, String img) {
    setState(() {
      int index = _favoriteList.indexWhere((item) => item['name'] == name);
      if (index != -1) {
        _favoriteList.removeAt(index);
      } else {
        _favoriteList.add({'name': name, 'loc': loc, 'img': img});
      }
    });
  }

  void _addReview(
      String destinationName, String user, int rating, String comment) {
    setState(() {
      if (!_destinationReviews.containsKey(destinationName)) {
        _destinationReviews[destinationName] = [];
      }
      _destinationReviews[destinationName]!.insert(0, {
        'user': user,
        'rating': rating,
        'comment': comment,
      });
    });
  }

  void _processSuccessfulPayment(
      TicketModel newTicket, String notificationMsg) {
    setState(() {
      _myTickets.insert(0, newTicket);
      _notifications.insert(0, notificationMsg);
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomeBody(
        favoriteList: _favoriteList,
        onFavoriteToggle: _toggleFavorite,
        reviewsData: _destinationReviews,
        onAddReview: _addReview,
        notificationsList: _notifications,
        onPaymentSuccess: _processSuccessfulPayment,
      ),
      JadwalScreen(myTickets: _myTickets),
      FavoritePage(
        favoriteList: _favoriteList,
        onDelete: (name) {
          setState(() {
            _favoriteList.removeWhere((item) => item['name'] == name);
          });
        },
      ),
      ProfileScreen(
        myTickets: _myTickets,
        onProfileUpdated: () {
          setState(() {});
        },
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF141D26),
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF1D2733),
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.white54,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month), label: 'Jadwal'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorit'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

// =========================================================================
// 7. WIDGETS - HOME BODY
// =========================================================================
class HomeBody extends StatefulWidget {
  final List<Map<String, String>> favoriteList;
  final Function(String, String, String) onFavoriteToggle;
  final Map<String, List<Map<String, dynamic>>> reviewsData;
  final Function(String, String, int, String) onAddReview;
  final List<String> notificationsList;
  final Function(TicketModel, String) onPaymentSuccess;

  const HomeBody({
    super.key,
    required this.favoriteList,
    required this.onFavoriteToggle,
    required this.reviewsData,
    required this.onAddReview,
    required this.notificationsList,
    required this.onPaymentSuccess,
  });

  @override
  State<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Semua';

  final List<Map<String, String>> allDestinations = [
    {
      'name': 'Kawah Putih Ciwidey',
      'loc': 'Kab. Bandung, Jawa Barat',
      'category': 'Alam',
      'price': 'Rp 30.000',
      'hours': '07.00 - 17.00',
      'desc':
          'Danau vulkanik eksotis dengan air berwarna putih kehijauan akibat kadar belerang tinggi.',
      'img':
          'https://img.inews.co.id/media/600/files/networks/2023/11/14/13051_kawah-putih.jpg'
    },
    {
      'name': 'Geopark Ciletuh',
      'loc': 'Sukabumi, Jawa Barat',
      'category': 'Alam',
      'price': 'Gratis (Kawasan)',
      'hours': '24 Jam',
      'desc':
          'Warisan dunia UNESCO yang menawarkan harmoni alam antara perbukitan purba, air terjun mega, dan pantai.',
      'img':
          'https://image.idntimes.com/post/20190702/collage-078251dc297ff695f958b4e7d5e02cc4.jpg'
    },
    {
      'name': 'Curug Cikuluwung',
      'loc': 'Bogor, Jawa Barat',
      'category': 'Alam',
      'price': 'Rp 35.000',
      'hours': '08.00 - 16.00',
      'desc':
          'Air terjun unik yang mengalir di antara apitan tebing batu raksasa eksotis menyerupai ngarai mini.',
      'img':
          'https://images.unsplash.com/photo-1589118949245-7d38baf380d6?q=80&w=500'
    },
  ];

  List<Map<String, String>> get _filteredDestinations {
    String query = _searchController.text.toLowerCase();
    return allDestinations.where((dest) {
      bool matchesCategory =
          _selectedCategory == 'Semua' || dest['category'] == _selectedCategory;
      bool matchesSearch = dest['name']!.toLowerCase().contains(query) ||
          dest['loc']!.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Row(children: [
                Text("KAWAN ",
                    style: TextStyle(
                        color: Colors.lightGreenAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 24)),
                Text("JALAN",
                    style: TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                        fontSize: 24)),
              ]),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NotificationListScreen(
                          notifications: widget.notificationsList),
                    ),
                  );
                },
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.notifications_none,
                          color: Colors.white),
                    ),
                    if (widget.notificationsList.isNotEmpty)
                      Positioned(
                        right: 4,
                        top: 4,
                        child: CircleAvatar(
                          radius: 7,
                          backgroundColor: Colors.red,
                          child: Text(
                            "${widget.notificationsList.length}",
                            style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        ),
                      )
                  ],
                ),
              )
            ]),
            const SizedBox(height: 20),
            TextField(
              controller: _searchController,
              onChanged: (val) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari destinasi atau kota tujuan...',
                prefixIcon: const Icon(Icons.search, color: Colors.white54),
                filled: true,
                fillColor: const Color(0xFF1D2733),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: ['Semua', 'Alam'].map((category) {
                  bool isSelected = _selectedCategory == category;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      selectedColor: Colors.blueAccent,
                      backgroundColor: const Color(0xFF1D2733),
                      labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.white60,
                          fontWeight: FontWeight.bold),
                      onSelected: (secure) {
                        setState(() => _selectedCategory = category);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 25),
            Text('Destinasi Wisata ($_selectedCategory)',
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 15),
            _filteredDestinations.isEmpty
                ? const Center(
                    child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("Destinasi tidak ditemukan.",
                            style: TextStyle(color: Colors.white38))))
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _filteredDestinations.length,
                    itemBuilder: (context, index) {
                      final dest = _filteredDestinations[index];
                      bool isFav = widget.favoriteList
                          .any((item) => item['name'] == dest['name']);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                            color: const Color(0xFF1D2733),
                            borderRadius: BorderRadius.circular(15)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(15)),
                                  child: Image.network(
                                    dest['img']!,
                                    height: 160,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (c, o, s) => Container(
                                        height: 160,
                                        color: Colors.white10,
                                        child: const Icon(
                                            Icons.image_not_supported)),
                                  ),
                                ),
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: CircleAvatar(
                                    backgroundColor: Colors.black54,
                                    child: IconButton(
                                      icon: Icon(
                                          isFav
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: isFav
                                              ? Colors.red
                                              : Colors.white),
                                      onPressed: () => widget.onFavoriteToggle(
                                          dest['name']!,
                                          dest['loc']!,
                                          dest['img']!),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.all(15),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(dest['name']!,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                          color: Colors.white)),
                                  const SizedBox(height: 4),
                                  Text(dest['desc']!,
                                      style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                          height: 1.4)),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text("Tiket: ${dest['price']}",
                                          style: const TextStyle(
                                              color: Colors.lightGreenAccent,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13)),
                                      Text("🕒 ${dest['hours']}",
                                          style: const TextStyle(
                                              color: Colors.white38,
                                              fontSize: 12)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                  left: 15, right: 15, bottom: 15),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => ReviewScreen(
                                                destinationName: dest['name']!,
                                                reviews: widget.reviewsData[
                                                        dest['name']!] ??
                                                    [],
                                                onAddReview:
                                                    widget.onAddReview))),
                                    icon:
                                        const Icon(Icons.rate_review, size: 16),
                                    label: const Text("Ulasan"),
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white10,
                                        elevation: 0),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => PaymentScreen(
                                                  destinationName:
                                                      dest['name']!,
                                                  onPaymentSuccess:
                                                      widget.onPaymentSuccess,
                                                ))),
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blueAccent),
                                    child: const Text("Pesan Tiket",
                                        style: TextStyle(color: Colors.white)),
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// 8. SCREENS - REVIEW SCREEN
// =========================================================================
class ReviewScreen extends StatefulWidget {
  final String destinationName;
  final List<Map<String, dynamic>> reviews;
  final Function(String, String, int, String) onAddReview;

  const ReviewScreen(
      {super.key,
      required this.destinationName,
      required this.reviews,
      required this.onAddReview});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final _commentController = TextEditingController();
  final _userController = TextEditingController();
  int _selectedRating = 5;

  void _submitReview() {
    String user = _userController.text.trim().isEmpty
        ? "Anonim"
        : _userController.text.trim();
    String comment = _commentController.text.trim();
    if (comment.isEmpty) return;

    widget.onAddReview(widget.destinationName, user, _selectedRating, comment);
    _commentController.clear();
    _userController.clear();
    setState(() => _selectedRating = 5);
  }

  @override
  void dispose() {
    _commentController.dispose();
    _userController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Review - ${widget.destinationName}")),
      body: Column(
        children: [
          Expanded(
            child: widget.reviews.isEmpty
                ? const Center(
                    child: Text("Belum ada review untuk tempat ini.",
                        style: TextStyle(color: Colors.white38),
                        textAlign: TextAlign.center))
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: widget.reviews.length,
                    itemBuilder: (context, index) {
                      final rev = widget.reviews[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(15)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(rev['user'],
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blueAccent)),
                                Row(
                                    children: List.generate(
                                        5,
                                        (i) => Icon(Icons.star,
                                            size: 14,
                                            color: i < rev['rating']
                                                ? Colors.orange
                                                : Colors.grey)))
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(rev['comment'],
                                style: const TextStyle(color: Colors.white70)),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            color: const Color(0xFF1D2733),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: _userController,
                    decoration: const InputDecoration(
                        hintText: "Nama Anda (Opsional)", filled: true)),
                const SizedBox(height: 8),
                TextField(
                    controller: _commentController,
                    decoration: const InputDecoration(
                        hintText: "Tulis komentar ulasan Anda...",
                        filled: true)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List.generate(
                          5,
                          (i) => IconButton(
                              icon: Icon(Icons.star,
                                  color: i < _selectedRating
                                      ? Colors.orange
                                      : Colors.grey),
                              onPressed: () =>
                                  setState(() => _selectedRating = i + 1))),
                    ),
                    ElevatedButton(
                        onPressed: _submitReview, child: const Text("Kirim"))
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

// =========================================================================
// 9. SCREENS - JADWAL SCREEN (FULLY FUNCTIONAL & DYNAMIC)
// =========================================================================
class JadwalScreen extends StatelessWidget {
  final List<TicketModel> myTickets;

  const JadwalScreen({super.key, required this.myTickets});

  @override
  Widget build(BuildContext context) {
    final upcomingTickets =
        myTickets.where((t) => t.status == "Mendatang").toList();

    return Scaffold(
      appBar: AppBar(
          title: const Text("Jadwal Perjalanan"),
          backgroundColor: Colors.transparent,
          elevation: 0),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (upcomingTickets.isNotEmpty) ...[
            const Text("Rencana Perjalanan Mendatang",
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueAccent)),
            const SizedBox(height: 10),
            ...upcomingTickets.map((ticket) => _buildJadwalCard(
                ticket.destination, ticket.date, "Mendatang", Colors.orange)),
            const SizedBox(height: 20),
          ],
          const Text("Riwayat Perjalanan Selesai",
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white54)),
          const SizedBox(height: 10),
          _buildJadwalCard(
              "Curug Cikuluwung", "02 Juni 2026", "Selesai", Colors.green),
          _buildJadwalCard(
              "Kawah Putih Ciwidey", "18 Mei 2026", "Selesai", Colors.green),
        ],
      ),
    );
  }

  Widget _buildJadwalCard(
      String title, String date, String status, Color statusColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: const Color(0xFF1D2733),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: statusColor.withOpacity(0.2), width: 1)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.white)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 12, color: Colors.white38),
                    const SizedBox(width: 6),
                    Text(date,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
                color: statusColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20)),
            child: Text(status,
                style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12)),
          )
        ],
      ),
    );
  }
}

// =========================================================================
// 10. SCREENS - FAVORITE SCREEN
// =========================================================================
class FavoritePage extends StatelessWidget {
  final List<Map<String, String>> favoriteList;
  final Function(String) onDelete;

  const FavoritePage(
      {super.key, required this.favoriteList, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("Favorit Saya"),
          backgroundColor: Colors.transparent,
          elevation: 0),
      body: favoriteList.isEmpty
          ? const Center(
              child: Text("Belum ada destinasi favorit yang ditambahkan.",
                  style: TextStyle(color: Colors.white54),
                  textAlign: TextAlign.center))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: favoriteList.length,
              itemBuilder: (context, index) {
                final item = favoriteList[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(15)),
                  child: ListTile(
                    title: Text(item['name']!,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(item['loc']!),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () => onDelete(item['name']!),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// =========================================================================
// 11. SCREENS - PAYMENT SCREEN (QRIS GATEWAY SIMULATION)
// =========================================================================
class PaymentScreen extends StatelessWidget {
  final String destinationName;
  final Function(TicketModel, String) onPaymentSuccess;

  const PaymentScreen(
      {super.key,
      required this.destinationName,
      required this.onPaymentSuccess});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pembayaran Tiket")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Invoice Pembayaran QRIS",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
            const SizedBox(height: 10),
            Text(destinationName,
                style: const TextStyle(fontSize: 18, color: Colors.blueAccent),
                textAlign: TextAlign.center),
            const SizedBox(height: 30),
            Center(
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15)),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.qr_code_2, size: 200, color: Colors.black),
                    SizedBox(height: 5),
                    Text("SIMULASI QRIS GATEWAY",
                        style: TextStyle(
                            color: Colors.grey,
                            fontSize: 10,
                            fontWeight: FontWeight.bold))
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text("Pindai QRIS di atas untuk menyelesaikan transaksi",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54)),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                String ticketId =
                    "KWJ-${100000 + (destinationName.hashCode % 900000)}";
                String textNotification =
                    "Pembayaran tiket '$destinationName' BERHASIL! Kode E-Ticket Anda: $ticketId.";

                onPaymentSuccess(
                    TicketModel(
                        id: ticketId,
                        destination: destinationName,
                        date: "02 Juni 2026",
                        status: "Mendatang"),
                    textNotification);

                showDialog(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Row(children: [
                      Icon(Icons.check_circle, color: Colors.green),
                      SizedBox(width: 10),
                      Text("Sukses")
                    ]),
                    content: const Text(
                        "Pembayaran Berhasil! E-Ticket Anda telah aktif dan tersimpan di tab Profil & Jadwal."),
                    actions: [
                      TextButton(
                          onPressed: () {
                            Navigator.pop(c);
                            Navigator.pop(context);
                          },
                          child: const Text("OK"))
                    ],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 16)),
              child: const Text("Konfirmasi Sudah Bayar",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// 12. SCREENS - PROFILE SCREEN
// =========================================================================
class ProfileScreen extends StatelessWidget {
  final List<TicketModel> myTickets;
  final VoidCallback onProfileUpdated;

  const ProfileScreen(
      {super.key, required this.myTickets, required this.onProfileUpdated});

  @override
  Widget build(BuildContext context) {
    final user = UserDatabase.currentUser;
    return Scaffold(
      appBar: AppBar(
          title: const Text("Profil Pengguna"),
          backgroundColor: Colors.transparent,
          elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const CircleAvatar(
                radius: 50,
                backgroundColor: Colors.blueAccent,
                child: Icon(Icons.person, size: 50, color: Colors.white)),
            const SizedBox(height: 15),
            Text(user?['name'] ?? 'Penjelajah Kawan',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(user?['email'] ?? 'user@gmail.com',
                style: const TextStyle(color: Colors.white54)),
            if (user?['phone'] != null && user!['phone']!.isNotEmpty)
              Text(user['phone']!,
                  style: const TextStyle(color: Colors.white38, fontSize: 13)),
            const SizedBox(height: 25),
            ElevatedButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const EditProfileScreen()),
                );
                onProfileUpdated();
              },
              icon: const Icon(Icons.edit, size: 16, color: Colors.white),
              label: const Text("Ubah Profil",
                  style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white10, elevation: 0),
            ),
            const SizedBox(height: 15),
            const Divider(color: Colors.white24),
            ListTile(
                leading: const Icon(Icons.confirmation_number,
                    color: Colors.lightGreenAccent),
                title: const Text("E-Ticket Saya"),
                subtitle: Text("${myTickets.length} Tiket aktif dibeli"),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            MyTicketsListScreen(bookedTickets: myTickets)),
                  );
                }),
            ListTile(
                leading:
                    const Icon(Icons.help_outline, color: Colors.orangeAccent),
                title: const Text("Pusat Bantuan"),
                subtitle: const Text("FAQ & Dukungan Layanan Wisata"),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const HelpCenterScreen()),
                  );
                }),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text("Keluar Akun",
                  style: TextStyle(color: Colors.redAccent)),
              onTap: () {
                UserDatabase.currentUser = null;
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const LoginScreen()),
                    (route) => false);
              },
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// 13. SCREENS - EDIT PROFILE
// =========================================================================
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final user = UserDatabase.currentUser;
    _nameController = TextEditingController(text: user?['name'] ?? '');
    _emailController = TextEditingController(text: user?['email'] ?? '');
    _phoneController = TextEditingController(text: user?['phone'] ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      UserDatabase.updateProfile(
        _nameController.text.trim(),
        _emailController.text.trim(),
        _phoneController.text.trim(),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Profil Anda berhasil diperbarui!'),
            backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profil")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  "Perbarui Informasi Akun",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueAccent),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 25),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Nama tidak boleh kosong!'
                      : null,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Akun',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty)
                      return 'Email tidak boleh kosong!';
                    if (!value.contains('@') || !value.contains('.'))
                      return 'Format email tidak valid!';
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Nomor Telepon / WhatsApp',
                    prefixIcon: Icon(Icons.phone),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Nomor telepon wajib diisi!'
                      : null,
                ),
                const SizedBox(height: 35),
                ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text("Simpan Perubahan",
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =========================================================================
// 14. SCREENS - PUSAT BANTUAN
// =========================================================================
class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pusat Bantuan")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              width: double.infinity,
              decoration: BoxDecoration(
                gradient:
                    const LinearGradient(colors: [Colors.blue, Colors.indigo]),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Halo, ada yang bisa dibantu?",
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  SizedBox(height: 6),
                  Text(
                      "Temukan solusi cepat atau hubungi admin layanan Kawan Jalan.",
                      style: TextStyle(color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Text("Kategori Bantuan",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2.3,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildHelpCategoryCard(
                    Icons.payment, "Pembayaran", Colors.green),
                _buildHelpCategoryCard(
                    Icons.confirmation_number, "Tiket & QR", Colors.orange),
                _buildHelpCategoryCard(
                    Icons.account_circle, "Kendala Akun", Colors.redAccent),
                _buildHelpCategoryCard(Icons.chat, "Hubungi CS", Colors.teal),
              ],
            ),
            const SizedBox(height: 30),
            const Text("Pertanyaan Populer (FAQ)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildFAQItem(
                "Bagaimana cara masuk ke area wisata dengan E-Ticket?",
                "Cukup buka menu 'Profil', klik 'E-Ticket Saya', lalu tunjukkan kode QR unik tiket Anda kepada petugas gerbang tiket masuk di lokasi wisata untuk dipindai."),
            _buildFAQItem("Apakah pembayaran via QRIS diproses otomatis?",
                "Ya, simulasi QRIS Gateway kami mendeteksi transaksi secara real-time. Setelah menekan tombol konfirmasi bayar, tiket langsung diterbitkan secara instan."),
            _buildFAQItem("Apakah tiket yang sudah dibeli bisa dibatalkan?",
                "Sesuai kebijakan platform Kawan Jalan, tiket yang sudah lunas dibayar tidak dapat dibatalkan atau di-refund uang kembali."),
            _buildFAQItem("Cara memperbarui data nama atau nomor WhatsApp?",
                "Anda dapat masuk ke tab 'Profil', lalu ketuk tombol 'Ubah Profil' di bawah info nama Anda untuk mengganti data secara berkala."),
          ],
        ),
      ),
    );
  }

  Widget _buildHelpCategoryCard(IconData icon, String label, Color color) {
    return Container(
      decoration: BoxDecoration(
          color: const Color(0xFF1D2733),
          borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 10),
          Text(label,
              style:
                  const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
          color: const Color(0xFF1D2733),
          borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        title: Text(question,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white70)),
        iconColor: Colors.blueAccent,
        childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
        children: [
          Text(answer,
              style: const TextStyle(
                  color: Colors.white54, fontSize: 13, height: 1.4)),
        ],
      ),
    );
  }
}

// =========================================================================
// 15. SCREENS - LIST E-TICKET SCREEN
// =========================================================================
class MyTicketsListScreen extends StatelessWidget {
  final List<TicketModel> bookedTickets;
  const MyTicketsListScreen({super.key, required this.bookedTickets});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("E-Ticket Anda")),
      body: bookedTickets.isEmpty
          ? const Center(
              child: Text(
                "Belum ada tiket yang terpesan.\nSilakan pilih destinasi di Beranda dan selesaikan pembayaran QRIS.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white38),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: bookedTickets.length,
              itemBuilder: (context, index) {
                final ticket = bookedTickets[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D2733),
                    borderRadius: BorderRadius.circular(15),
                    border:
                        Border.all(color: Colors.blueAccent.withOpacity(0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.qr_code,
                          size: 45, color: Colors.white70),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ticket.destination,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text("Kode ID: ${ticket.id}",
                                style: const TextStyle(
                                    color: Colors.orange,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold)),
                            Text("Tanggal: ${ticket.date}",
                                style: const TextStyle(
                                    color: Colors.white38, fontSize: 11)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8)),
                        child: const Text("LUNAS",
                            style: TextStyle(
                                color: Colors.green,
                                fontSize: 11,
                                fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                );
              },
            ),
    );
  }
}

// =========================================================================
// 16. SCREENS - NOTIFICATION LIST SCREEN
// =========================================================================
class NotificationListScreen extends StatelessWidget {
  final List<String> notifications;
  const NotificationListScreen({super.key, required this.notifications});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notifikasi Sistem")),
      body: notifications.isEmpty
          ? const Center(
              child: Text("Kotak masuk kosong. Belum ada aktivitas baru.",
                  style: TextStyle(color: Colors.white38)))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.receipt_long,
                          color: Colors.blueAccent, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Transaksi Berhasil",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.lightGreenAccent)),
                            const SizedBox(height: 4),
                            Text(notifications[index],
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 13)),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              },
            ),
    );
  }
}
