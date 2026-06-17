// 1. كلاس طلب إنشاء حساب جديد (Signup)
// بنبعت فيه البيانات اللي الباك إيند مستنيها عشان يكريت الحساب
class SignupRequest {
  final String name;
  final String email;
  final String password;

  SignupRequest({
    required this.name,
    required this.email,
    required this.password,
  });

  // تحويل البيانات لـ Map عشان تتبعت بصيغة JSON للباك إيند
  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "email": email,
      "password": password,
    };
  }
}

// 2. كلاس طلب تسجيل الدخول (Login)
class LoginRequest {
  final String email;
  final String password;

  LoginRequest({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      "email": email,
      "password": password,
    };
  }
}