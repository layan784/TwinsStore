// modules/auth/controllers/user_controller.dart
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/database.dart';

class UserController extends GetxController {
  // متغيرات لتخزين بيانات المستخدم
  final RxString username = 'ضيف'.obs;
  final RxString phone = ''.obs;
  final RxString password = ''.obs;
  final RxString email = ''.obs;
  final RxInt userId = 0.obs;
  final RxBool isLoggedIn = false.obs;

  final DatabaseHelper _databaseHelper = DatabaseHelper();
  @override
  void onInit() {
    super.onInit();
    print('🔄 UserController تم تهيئته');

    // تأخير التحميل قليلاً للتأكد من أن everything جاهز
    Future.delayed(Duration(milliseconds: 500), () {
      _loadUserFromStorage();
    });
  }

  // دالة لتسجيل بيانات المستخدم مع قاعدة البيانات
  Future<bool> setUserData(String name, String userEmail, String userPassword, {String? userPhone}) async {
    try {
      final userId = await _databaseHelper.insert('users', {
        'name': name,
        'email': userEmail,
        'password': userPassword,
        'phone': userPhone ?? '',
        'created_at': DateTime.now().millisecondsSinceEpoch,
      });

      if (userId > 0) {
        username.value = name;
        email.value = userEmail;
        password.value = userPassword;
        if (userPhone != null) phone.value = userPhone;
        this.userId.value = userId;
        isLoggedIn.value = true;
        await _saveUserToStorage(userId); // إضافة جديدة
        return true;
      }
      return false;
    } catch (e) {
      print('Error saving user to database: $e');
      return false;
    }
  }

  // دالة لتسجيل الدخول مع التحقق من قاعدة البيانات
  Future<bool> login(String userEmail, String userPassword) async {
    try {
      final users = await _databaseHelper.query(
          'users',
          where: 'email = ? AND password = ?',
          whereArgs: [userEmail, userPassword]
      );

      if (users.isNotEmpty) {
        final user = users.first;
        username.value = user['name'];
        email.value = user['email'];
        password.value = user['password'];
        phone.value = user['phone'] ?? '';
        userId.value = user['id'];
        isLoggedIn.value = true;
        await _saveUserToStorage(user['id']); // إضافة جديدة
        return true;
      }
      return false;
    } catch (e) {
      print('Error logging in: $e');
      return false;
    }
  }

  // دالة لتسجيل الخروج
  void logout() {
    username.value = 'ضيف';
    phone.value = '';
    password.value = '';
    email.value = '';
    userId.value = 0;
    isLoggedIn.value = false;
    _clearUserFromStorage(); // إضافة جديدة
  }

  // دالة للحصول على الاسم الأول فقط
  String get firstName {
    if (username.value.contains(' ')) {
      return username.value.split(' ')[0];
    }
    return username.value;
  }

  // تحديث رقم الهاتف في قاعدة البيانات
  Future<void> updatePhone(String newPhone) async {
    try {
      if (isLoggedIn.value && userId.value > 0) {
        await _databaseHelper.update(
            'users',
            {'phone': newPhone},
            where: 'id = ?',
            whereArgs: [userId.value]
        );
        phone.value = newPhone;
      }
    } catch (e) {
      print('Error updating phone: $e');
    }
  }

  // تحديث كلمة المرور في قاعدة البيانات
  Future<void> updatePassword(String newPassword) async {
    try {
      if (isLoggedIn.value && userId.value > 0) {
        await _databaseHelper.update(
            'users',
            {'password': newPassword},
            where: 'id = ?',
            whereArgs: [userId.value]
        );
        password.value = newPassword;
      }
    } catch (e) {
      print('Error updating password: $e');
    }
  }

  // تحميل بيانات المستخدم من قاعدة البيانات (إذا كان مسجل دخول)
  Future<void> loadUserData() async {
    try {
      if (isLoggedIn.value && userId.value > 0) {
        final users = await _databaseHelper.query(
            'users',
            where: 'id = ?',
            whereArgs: [userId.value]
        );

        if (users.isNotEmpty) {
          final user = users.first;
          username.value = user['name'];
          email.value = user['email'];
          password.value = user['password'];
          phone.value = user['phone'] ?? '';
        }
      }
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  // تحميل بيانات المستخدم من التخزين المحلي
  Future<void> _loadUserFromStorage() async {
    try {
      print('🔍 بدء تحميل بيانات المستخدم من الذاكرة...');

      final sharedPreferences = await SharedPreferences.getInstance();
      final savedUserId = sharedPreferences.getInt('userId');
      final savedIsLoggedIn = sharedPreferences.getBool('isLoggedIn') ?? false;

      print('📋 البيانات في SharedPreferences: isLoggedIn=$savedIsLoggedIn, userId=$savedUserId');

      if (savedIsLoggedIn && savedUserId != null && savedUserId > 0) {
        final users = await _databaseHelper.query(
            'users',
            where: 'id = ?',
            whereArgs: [savedUserId]
        );

        if (users.isNotEmpty) {
          final user = users.first;
          isLoggedIn.value = true;
          userId.value = user['id'];
          username.value = user['name'];
          email.value = user['email'] ?? '';
          phone.value = user['phone'] ?? '';
          password.value = user['password'] ?? '';

          print('🎯 تم تحميل بيانات المستخدم: ${user['name']}');
          print('✅ isLoggedIn أصبح: ${isLoggedIn.value}');
          print('✅ userId أصبح: ${userId.value}');
        }
      }
    } catch (e) {
      print('❌ خطأ في تحميل البيانات: $e');
    }
  }
  // حفظ بيانات المستخدم في التخزين المحلي
  Future<void> _saveUserToStorage(int id) async {
    try {
      final sharedPreferences = await SharedPreferences.getInstance();
      await sharedPreferences.setBool('isLoggedIn', true);
      await sharedPreferences.setInt('userId', id);
    } catch (e) {
      print('Error saving user to storage: $e');
    }
  }

  // مسح بيانات المستخدم من التخزين المحلي
  Future<void> _clearUserFromStorage() async {
    try {
      final sharedPreferences = await SharedPreferences.getInstance();
      await sharedPreferences.remove('isLoggedIn');
      await sharedPreferences.remove('userId');
    } catch (e) {
      print('Error clearing user from storage: $e');
    }
  }
}