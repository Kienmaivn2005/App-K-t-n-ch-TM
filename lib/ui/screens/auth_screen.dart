import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/planner_provider.dart';
import '../../services/ttn_database.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

enum AuthTab { studentLogin, adminLogin, register }

class _AuthScreenState extends State<AuthScreen> {
  AuthTab _currentTab = AuthTab.studentLogin;
  bool _isRegisterAdmin = false; // Toggle giữa Đăng ký Sinh viên & Đăng ký Admin

  // Controllers cho Đăng nhập Sinh viên
  final _studentIdController = TextEditingController(text: '23103035');
  final _passwordController = TextEditingController(text: 'Kien21112005@');

  // Controllers cho Đăng nhập Admin
  final _adminUserController = TextEditingController(text: 'admin');
  final _adminPasswordController = TextEditingController(text: 'admin123');

  // Controllers cho Đăng ký Sinh viên
  final _regMsvController = TextEditingController();
  final _regFullNameController = TextEditingController();
  final _regMajorController = TextEditingController(text: 'Công nghệ thông tin');
  final _regCohortController = TextEditingController(text: 'K23');
  final _regPasswordController = TextEditingController();
  final _regConfirmPasswordController = TextEditingController();

  // Controllers cho Đăng ký Admin
  final _regAdminNameController = TextEditingController();
  final _regAdminUserController = TextEditingController();
  final _regAdminEmailController = TextEditingController();
  final _regAdminRoleController = TextEditingController(text: 'Cán bộ Phòng Đào tạo ĐH Tây Nguyên');
  final _regAdminSecretKeyController = TextEditingController(text: 'TTNADMIN');
  final _regAdminPasswordController = TextEditingController();
  final _regAdminConfirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureAdminPassword = true;
  bool _obscureRegPassword = true;
  bool _obscureConfirmPassword = true;
  bool _rememberMe = true;
  bool _isLoading = false;

  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _studentIdController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _studentIdController.dispose();
    _passwordController.dispose();
    _adminUserController.dispose();
    _adminPasswordController.dispose();
    _regMsvController.dispose();
    _regFullNameController.dispose();
    _regMajorController.dispose();
    _regCohortController.dispose();
    _regPasswordController.dispose();
    _regConfirmPasswordController.dispose();
    _regAdminNameController.dispose();
    _regAdminUserController.dispose();
    _regAdminEmailController.dispose();
    _regAdminRoleController.dispose();
    _regAdminSecretKeyController.dispose();
    _regAdminPasswordController.dispose();
    _regAdminConfirmPasswordController.dispose();
    super.dispose();
  }

  // Xử lý Đăng ký Sinh viên mới
  void _handleStudentRegister(PlannerProvider planner) async {
    final msv = _regMsvController.text.trim();
    final name = _regFullNameController.text.trim();
    final major = _regMajorController.text.trim().isNotEmpty ? _regMajorController.text.trim() : 'Công nghệ thông tin';
    final cohort = _regCohortController.text.trim().isNotEmpty ? _regCohortController.text.trim() : 'K23';
    final pwd = _regPasswordController.text.trim();
    final confirmPwd = _regConfirmPasswordController.text.trim();

    if (msv.isEmpty || name.isEmpty) {
      setState(() => _errorMessage = 'Vui lòng nhập đầy đủ Mã số sinh viên (MSSV) và Họ và tên!');
      return;
    }

    if (pwd.length < 6) {
      setState(() => _errorMessage = 'Mật khẩu phải có độ dài tối thiểu từ 6 ký tự!');
      return;
    }

    if (pwd != confirmPwd) {
      setState(() => _errorMessage = 'Mật khẩu xác nhận không khớp! Vui lòng kiểm tra lại.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    await Future.delayed(const Duration(milliseconds: 400));

    // Thêm sinh viên vào CSDL
    TTNDatabase.addCustomStudent(
      studentId: msv,
      fullName: name,
      major: major,
      cohort: cohort,
      password: pwd,
    );

    if (mounted) {
      planner.login(
        studentId: msv,
        password: pwd,
        fullName: name,
        major: major,
        cohort: cohort,
      );
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text('🎉 Đăng ký thành công! Chào mừng sinh viên $name ($msv)'),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF16A34A),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  // Xử lý Đăng ký Quản trị viên (Admin) mới
  void _handleAdminRegister(PlannerProvider planner) async {
    final name = _regAdminNameController.text.trim();
    final username = _regAdminUserController.text.trim();
    final email = _regAdminEmailController.text.trim();
    final role = _regAdminRoleController.text.trim();
    final secretKey = _regAdminSecretKeyController.text.trim();
    final pwd = _regAdminPasswordController.text.trim();
    final confirmPwd = _regAdminConfirmPasswordController.text.trim();

    if (name.isEmpty || username.isEmpty) {
      setState(() => _errorMessage = 'Vui lòng nhập Họ tên và Tên đăng nhập Quản trị viên!');
      return;
    }

    if (secretKey.isEmpty) {
      setState(() => _errorMessage = 'Vui lòng nhập Mã kích hoạt Admin (Secret Key: gợi ý TTNADMIN)!');
      return;
    }

    if (pwd.length < 6) {
      setState(() => _errorMessage = 'Mật khẩu Admin phải có độ dài tối thiểu từ 6 ký tự!');
      return;
    }

    if (pwd != confirmPwd) {
      setState(() => _errorMessage = 'Mật khẩu xác nhận không khớp!');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    await Future.delayed(const Duration(milliseconds: 400));

    final success = TTNDatabase.registerAdmin(
      username: username,
      password: pwd,
      fullName: name,
      role: role,
      email: email,
      secretKey: secretKey,
    );

    if (!success) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Mã kích hoạt Admin không hợp lệ! Vui lòng dùng mã kích hoạt nhà trường (Gợi ý: TTNADMIN hoặc ADMIN2026).';
        });
      }
      return;
    }

    if (mounted) {
      planner.loginAdmin(
        username: username,
        fullName: name,
        role: role,
        email: email,
      );
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text('👑 Chào mừng Quản trị viên $name đã đăng ký thành công!'),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF7C3AED),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  // Xử lý Đăng nhập Sinh viên
  void _handleStudentLogin(PlannerProvider planner) async {
    final msv = _studentIdController.text.trim();
    final pwd = _passwordController.text.trim();

    if (msv.isEmpty) {
      setState(() => _errorMessage = 'Vui lòng nhập Mã số sinh viên (MSSV)!');
      return;
    }

    if (pwd.isEmpty) {
      setState(() => _errorMessage = 'Vui lòng nhập mật khẩu tài khoản sinh viên!');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    await Future.delayed(const Duration(milliseconds: 300));

    // 1. Kiểm tra mã sinh viên có tồn tại trong hệ thống TTN không
    final ttnStudent = TTNDatabase.getStudent(msv);
    final existsInDb = ttnStudent != null ||
        TTNDatabase.studentBirthDates.containsKey(msv) ||
        TTNDatabase.studentPasswords.containsKey(msv);

    if (!existsInDb) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Mã sinh viên $msv không tồn tại trong hệ thống! Vui lòng kiểm tra lại MSSV hoặc chọn tab Đăng ký.';
        });
      }
      return;
    }

    // 2. Xác thực mật khẩu chính xác cho từng mã sinh viên
    final isPasswordValid = TTNDatabase.verifyPassword(msv, pwd);

    if (!isPasswordValid) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Mật khẩu không chính xác cho sinh viên $msv!\nVui lòng kiểm tra và nhập đúng mật khẩu tài khoản.';
        });
      }
      return;
    }

    final fullName = ttnStudent != null ? ttnStudent['fullName'] as String : (msv == '23103035' ? 'Mai Đàm Thế Kiên' : 'Sinh viên TTN');
    final major = ttnStudent != null && ttnStudent['major'] != null ? ttnStudent['major'] as String : 'Công nghệ thông tin';
    final cohort = ttnStudent != null && ttnStudent['cohort'] != null ? ttnStudent['cohort'] as String : 'K23';

    if (mounted) {
      planner.login(
        studentId: msv,
        password: pwd,
        fullName: fullName,
        major: major,
        cohort: cohort,
      );
      setState(() => _isLoading = false);
    }
  }

  // Xử lý Đăng nhập Admin
  void _handleAdminLogin(PlannerProvider planner) async {
    final username = _adminUserController.text.trim();
    final pwd = _adminPasswordController.text.trim();

    if (username.isEmpty) {
      setState(() => _errorMessage = 'Vui lòng nhập Tên tài khoản hoặc Email Quản trị viên!');
      return;
    }

    if (pwd.isEmpty) {
      setState(() => _errorMessage = 'Vui lòng nhập mật khẩu Quản trị viên!');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    await Future.delayed(const Duration(milliseconds: 300));

    final isSuccess = TTNDatabase.verifyAdmin(username, pwd);

    if (!isSuccess) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Tài khoản hoặc mật khẩu Quản trị viên không chính xác! (Mặc định: admin / admin123)';
        });
      }
      return;
    }

    final adminData = TTNDatabase.getAdmin(username);
    final fullName = adminData != null ? adminData['fullName'] as String : 'TS. Trần Quản Trị';
    final role = adminData != null ? adminData['role'] as String : 'Trưởng phòng Đào tạo ĐH Tây Nguyên';
    final email = adminData != null ? adminData['email'] as String : '$username@ttn.edu.vn';

    if (mounted) {
      planner.loginAdmin(
        username: username,
        fullName: fullName,
        role: role,
        email: email,
      );
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.verified_user_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text('👑 Đăng nhập Quản trị viên thành công: $fullName ($role)'),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF7C3AED),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  // Đăng nhập nhanh 1-click cho Sinh viên
  void _loginQuickStudent(PlannerProvider planner, String msv, String name) {
    _studentIdController.text = msv;
    final pwd = TTNDatabase.getPasswordForStudent(msv);
    _passwordController.text = pwd;
    final ttnStudent = TTNDatabase.getStudent(msv);
    final effMajor = ttnStudent != null && ttnStudent['major'] != null ? ttnStudent['major'] as String : 'Công nghệ thông tin';
    final effCohort = ttnStudent != null && ttnStudent['cohort'] != null ? ttnStudent['cohort'] as String : 'K23';
    planner.login(
      studentId: msv,
      password: pwd,
      fullName: name,
      major: effMajor,
      cohort: effCohort,
    );
  }

  // Đăng nhập nhanh 1-click cho Admin
  void _loginQuickAdmin(PlannerProvider planner) {
    _adminUserController.text = 'admin';
    _adminPasswordController.text = 'admin123';
    final adminData = TTNDatabase.getAdmin('admin');
    final fullName = adminData != null ? adminData['fullName'] as String : 'TS. Trần Quản Trị';
    final role = adminData != null ? adminData['role'] as String : 'Trưởng phòng Đào tạo ĐH Tây Nguyên';
    planner.loginAdmin(
      username: 'admin',
      fullName: fullName,
      role: role,
      email: 'admin@ttn.edu.vn',
    );
  }

  @override
  Widget build(BuildContext context) {
    final planner = context.watch<PlannerProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Dark slate aesthetic sang trọng
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Brand Header với Logo UniPlan ĐH Tây Nguyên
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF1D4ED8), Color(0xFFF97316)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF1D4ED8).withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(Icons.school_rounded, color: Colors.white, size: 32),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'UniPlan Tây Nguyên',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0F172A),
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Cổng Đăng Ký Tín Chỉ & Thời Khóa Biểu Thông Minh',
                            style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Tabs: Sinh Viên | Quản Trị Viên (Admin) | Đăng Ký Mới
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          _buildTabItem(
                            tab: AuthTab.studentLogin,
                            label: 'Sinh Viên',
                            icon: Icons.person_rounded,
                            activeColor: const Color(0xFF1D4ED8),
                          ),
                          _buildTabItem(
                            tab: AuthTab.adminLogin,
                            label: 'Admin',
                            icon: Icons.admin_panel_settings_rounded,
                            activeColor: const Color(0xFF7C3AED),
                          ),
                          _buildTabItem(
                            tab: AuthTab.register,
                            label: 'Đăng Ký',
                            icon: Icons.person_add_alt_1_rounded,
                            activeColor: const Color(0xFF16A34A),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // FORM NỘI DUNG TƯƠNG ỨNG
                    if (_currentTab == AuthTab.studentLogin)
                      _buildStudentLoginForm(planner)
                    else if (_currentTab == AuthTab.adminLogin)
                      _buildAdminLoginForm(planner)
                    else
                      _buildRegisterForm(planner),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabItem({
    required AuthTab tab,
    required String label,
    required IconData icon,
    required Color activeColor,
  }) {
    final isSelected = _currentTab == tab;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _currentTab = tab;
            _errorMessage = null;
          });
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: isSelected ? activeColor : const Color(0xFF64748B)),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? activeColor : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // 1. FORM ĐĂNG NHẬP SINH VIÊN
  // ===========================================================================
  Widget _buildStudentLoginForm(PlannerProvider planner) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(
          child: Text(
            'Đăng Nhập Cổng Sinh Viên',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
        ),
        const SizedBox(height: 4),
        const Center(
          child: Text(
            'Nhập MSSV và mật khẩu để tra cứu TKB và đăng ký tín chỉ',
            style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 16),

        // MSSV
        TextField(
          controller: _studentIdController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Mã số sinh viên (MSSV)',
            hintText: 'VD: 23103035',
            prefixIcon: const Icon(Icons.badge_outlined, size: 20, color: Color(0xFF1D4ED8)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
          ),
        ),
        const SizedBox(height: 14),

        // Mật khẩu
        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            labelText: 'Mật khẩu sinh viên',
            hintText: 'Nhập mật khẩu',
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20, color: Color(0xFF1D4ED8)),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 20,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
          ),
          onSubmitted: (_) => _handleStudentLogin(planner),
        ),

        if (_errorMessage != null) ...[
          const SizedBox(height: 10),
          _buildErrorBanner(_errorMessage!),
        ],
        const SizedBox(height: 10),

        // Ghi nhớ & Quên mật khẩu
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Checkbox(
                  value: _rememberMe,
                  activeColor: const Color(0xFF1D4ED8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  onChanged: (val) => setState(() => _rememberMe = val ?? true),
                ),
                const Text('Ghi nhớ đăng nhập', style: TextStyle(fontSize: 12, color: Color(0xFF475569))),
              ],
            ),
            TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              onPressed: () {
                final currentMsv = _studentIdController.text.trim();
                final appPwd = TTNDatabase.getPasswordForStudent(currentMsv);
                final expectedFormat = TTNDatabase.getBirthDateForStudent(currentMsv);
                final defaultDigits = expectedFormat.replaceAll('/', '');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(currentMsv.isNotEmpty
                        ? '💡 Mật khẩu của SV $currentMsv là: $appPwd (hoặc ngày sinh: $defaultDigits)'
                        : '💡 Gợi ý: Mật khẩu mặc định là mật khẩu app (VD: Kien21112005@) hoặc ngày sinh ddmmyyyy!'),
                    backgroundColor: const Color(0xFF1D4ED8),
                    duration: const Duration(seconds: 4),
                  ),
                );
              },
              child: const Text('Quên mật khẩu?', style: TextStyle(fontSize: 12, color: Color(0xFF1D4ED8))),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Nút Đăng nhập Sinh viên
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1D4ED8),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
          ),
          onPressed: _isLoading ? null : () => _handleStudentLogin(planner),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.login_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('Đăng Nhập Sinh Viên', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
        ),
        const SizedBox(height: 16),

        // 1-Click Demo Accounts Divider
        const Row(
          children: [
            Expanded(child: Divider()),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                'Tài Khoản Mẫu TTN (1-Click)',
                style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontWeight: FontWeight.w600),
              ),
            ),
            Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 10),

        _buildQuickAccountTile(
          planner: planner,
          msv: '23103035',
          name: 'Mai Đàm Thế Kiên',
          desc: 'K23 CNTT • Khớp 100% TKB Cổng TTN (9 buổi học)',
          isPrimary: true,
        ),
        const SizedBox(height: 6),
        _buildQuickAccountTile(
          planner: planner,
          msv: '23103023',
          name: 'Nguyễn Huy Hoàng',
          desc: 'K23 CNTT • Khớp TKB Cổng TTN',
        ),
        const SizedBox(height: 6),
        _buildQuickAccountTile(
          planner: planner,
          msv: '23772018',
          name: 'Nguyễn Hoàng Nam',
          desc: 'K23 Bác sĩ Y khoa • Khoa Y Dược',
        ),
        const SizedBox(height: 6),
        _buildQuickAccountTile(
          planner: planner,
          msv: '23101015',
          name: 'Trần Đình Trọng',
          desc: 'K23 Sư phạm Toán học • Khoa Sư phạm',
        ),
      ],
    );
  }

  // ===========================================================================
  // 2. FORM ĐĂNG NHẬP QUẢN TRỊ VIÊN (ADMIN)
  // ===========================================================================
  Widget _buildAdminLoginForm(PlannerProvider planner) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(
          child: Text(
            'Cổng Đăng Nhập Quản Trị Viên (Admin)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF5B21B6)),
          ),
        ),
        const SizedBox(height: 4),
        const Center(
          child: Text(
            'Dành cho Cán bộ Đào tạo, Trưởng khoa và Ban quản trị hệ thống',
            style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 16),

        // Username / Email Admin
        TextField(
          controller: _adminUserController,
          decoration: InputDecoration(
            labelText: 'Tài khoản Admin / Email',
            hintText: 'admin hoặc admin@ttn.edu.vn',
            prefixIcon: const Icon(Icons.admin_panel_settings_outlined, size: 20, color: Color(0xFF7C3AED)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: const Color(0xFFFBF8FF),
          ),
        ),
        const SizedBox(height: 14),

        // Password Admin
        TextField(
          controller: _adminPasswordController,
          obscureText: _obscureAdminPassword,
          decoration: InputDecoration(
            labelText: 'Mật khẩu Quản trị viên',
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20, color: Color(0xFF7C3AED)),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureAdminPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 20,
              ),
              onPressed: () => setState(() => _obscureAdminPassword = !_obscureAdminPassword),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: const Color(0xFFFBF8FF),
          ),
          onSubmitted: (_) => _handleAdminLogin(planner),
        ),

        if (_errorMessage != null) ...[
          const SizedBox(height: 10),
          _buildErrorBanner(_errorMessage!),
        ],
        const SizedBox(height: 8),

        // Hint tài khoản mặc định
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F3FF),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFDDD6FE)),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: Color(0xFF7C3AED)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tài khoản Admin mặc định: admin • Mật khẩu: admin123',
                  style: TextStyle(fontSize: 11.5, color: Color(0xFF6D28D9), fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Nút Đăng nhập Admin
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF7C3AED),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
          ),
          onPressed: _isLoading ? null : () => _handleAdminLogin(planner),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.verified_user_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('Đăng Nhập Với Quyền Admin', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
        ),
        const SizedBox(height: 12),

        // Nút 1-Click Đăng nhập nhanh Admin
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF7C3AED),
            side: const BorderSide(color: Color(0xFFC4B5FD)),
            padding: const EdgeInsets.symmetric(vertical: 11),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: const Icon(Icons.bolt, size: 18),
          label: const Text('⚡ Đăng Nhập Nhanh Admin (1-Click Test)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          onPressed: () => _loginQuickAdmin(planner),
        ),
        const SizedBox(height: 14),

        // Chuyển sang Đăng ký Admin
        Center(
          child: TextButton.icon(
            icon: const Icon(Icons.person_add_rounded, size: 16, color: Color(0xFF7C3AED)),
            label: const Text('Đăng ký tài khoản Quản trị viên mới', style: TextStyle(fontSize: 12.5, color: Color(0xFF7C3AED), fontWeight: FontWeight.bold)),
            onPressed: () {
              setState(() {
                _currentTab = AuthTab.register;
                _isRegisterAdmin = true;
                _errorMessage = null;
              });
            },
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // 3. FORM ĐĂNG KÝ MỚI (SINH VIÊN HOẶC ADMIN)
  // ===========================================================================
  Widget _buildRegisterForm(PlannerProvider planner) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Chuyển loại tài khoản đăng ký
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => setState(() {
                    _isRegisterAdmin = false;
                    _errorMessage = null;
                  }),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      color: !_isRegisterAdmin ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: !_isRegisterAdmin
                          ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4)]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        'Đăng Ký Sinh Viên',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: !_isRegisterAdmin ? const Color(0xFF16A34A) : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() {
                    _isRegisterAdmin = true;
                    _errorMessage = null;
                  }),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      color: _isRegisterAdmin ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: _isRegisterAdmin
                          ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4)]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        'Đăng Ký Quản Trị Viên',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _isRegisterAdmin ? const Color(0xFF7C3AED) : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (!_isRegisterAdmin) ...[
          // --- ĐĂNG KÝ SINH VIÊN ---
          TextField(
            controller: _regMsvController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Mã số sinh viên (MSSV) *',
              hintText: 'VD: 23103099',
              prefixIcon: const Icon(Icons.badge_outlined, size: 20, color: Color(0xFF16A34A)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _regFullNameController,
            decoration: InputDecoration(
              labelText: 'Họ và tên sinh viên *',
              hintText: 'VD: Nguyễn Văn An',
              prefixIcon: const Icon(Icons.person_outline_rounded, size: 20, color: Color(0xFF16A34A)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _regMajorController,
                  decoration: InputDecoration(
                    labelText: 'Ngành học',
                    hintText: 'Công nghệ thông tin',
                    prefixIcon: const Icon(Icons.school_outlined, size: 18),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _regCohortController,
                  decoration: InputDecoration(
                    labelText: 'Khóa',
                    hintText: 'K23',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _regPasswordController,
            obscureText: _obscureRegPassword,
            decoration: InputDecoration(
              labelText: 'Mật khẩu (tối thiểu 6 ký tự) *',
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20, color: Color(0xFF16A34A)),
              suffixIcon: IconButton(
                icon: Icon(_obscureRegPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                onPressed: () => setState(() => _obscureRegPassword = !_obscureRegPassword),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _regConfirmPasswordController,
            obscureText: _obscureConfirmPassword,
            decoration: InputDecoration(
              labelText: 'Xác nhận lại mật khẩu *',
              prefixIcon: const Icon(Icons.lock_reset_rounded, size: 20, color: Color(0xFF16A34A)),
              suffixIcon: IconButton(
                icon: Icon(_obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
            onSubmitted: (_) => _handleStudentRegister(planner),
          ),
        ] else ...[
          // --- ĐĂNG KÝ QUẢN TRỊ VIÊN ---
          TextField(
            controller: _regAdminNameController,
            decoration: InputDecoration(
              labelText: 'Họ và tên Quản trị viên / Cán bộ *',
              hintText: 'VD: TS. Nguyễn Văn Quản',
              prefixIcon: const Icon(Icons.person_outline_rounded, size: 20, color: Color(0xFF7C3AED)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: const Color(0xFFFBF8FF),
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _regAdminUserController,
            decoration: InputDecoration(
              labelText: 'Tên đăng nhập Admin *',
              hintText: 'VD: admin_nguyen',
              prefixIcon: const Icon(Icons.badge_outlined, size: 20, color: Color(0xFF7C3AED)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: const Color(0xFFFBF8FF),
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _regAdminEmailController,
            decoration: InputDecoration(
              labelText: 'Email công vụ',
              hintText: 'admin@ttn.edu.vn',
              prefixIcon: const Icon(Icons.email_outlined, size: 20, color: Color(0xFF7C3AED)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: const Color(0xFFFBF8FF),
            ),
          ),
          const SizedBox(height: 12),

          // Mã kích hoạt Admin (Secret Key)
          TextField(
            controller: _regAdminSecretKeyController,
            decoration: InputDecoration(
              labelText: 'Mã kích hoạt Admin (Secret Key) *',
              hintText: 'Mặc định: TTNADMIN',
              helperText: 'Gợi ý mã nhà trường: TTNADMIN hoặc ADMIN2026',
              prefixIcon: const Icon(Icons.vpn_key_rounded, size: 20, color: Color(0xFFD97706)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: const Color(0xFFFFFBEB),
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _regAdminPasswordController,
            obscureText: _obscureRegPassword,
            decoration: InputDecoration(
              labelText: 'Mật khẩu Admin *',
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20, color: Color(0xFF7C3AED)),
              suffixIcon: IconButton(
                icon: Icon(_obscureRegPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                onPressed: () => setState(() => _obscureRegPassword = !_obscureRegPassword),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: const Color(0xFFFBF8FF),
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _regAdminConfirmPasswordController,
            obscureText: _obscureConfirmPassword,
            decoration: InputDecoration(
              labelText: 'Xác nhận lại mật khẩu Admin *',
              prefixIcon: const Icon(Icons.lock_reset_rounded, size: 20, color: Color(0xFF7C3AED)),
              suffixIcon: IconButton(
                icon: Icon(_obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: const Color(0xFFFBF8FF),
            ),
            onSubmitted: (_) => _handleAdminRegister(planner),
          ),
        ],

        if (_errorMessage != null) ...[
          const SizedBox(height: 12),
          _buildErrorBanner(_errorMessage!),
        ],
        const SizedBox(height: 16),

        // Nút bấm Đăng ký
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _isRegisterAdmin ? const Color(0xFF7C3AED) : const Color(0xFF16A34A),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
          ),
          onPressed: _isLoading
              ? null
              : () => _isRegisterAdmin ? _handleAdminRegister(planner) : _handleStudentRegister(planner),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(_isRegisterAdmin ? Icons.admin_panel_settings_rounded : Icons.check_circle_outline_rounded, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      _isRegisterAdmin ? 'Tạo Tài Khoản Quản Trị Viên' : 'Tạo Tài Khoản Sinh Viên & Vào App',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 12),

        // Nút quay lại đăng nhập
        TextButton(
          onPressed: () => setState(() {
            _currentTab = _isRegisterAdmin ? AuthTab.adminLogin : AuthTab.studentLogin;
            _errorMessage = null;
          }),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.arrow_back_rounded, size: 16, color: Color(0xFF2563EB)),
              SizedBox(width: 6),
              Text(
                'Đã có tài khoản? Quay lại đăng nhập',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, size: 16, color: Color(0xFFDC2626)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626), fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccountTile({
    required PlannerProvider planner,
    required String msv,
    required String name,
    required String desc,
    bool isPrimary = false,
  }) {
    return InkWell(
      onTap: () => _loginQuickStudent(planner, msv, name),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isPrimary ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isPrimary ? const Color(0xFF93C5FD) : const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: const Color(0xFF2563EB),
              child: const Text(
                'SV',
                style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                      const SizedBox(width: 6),
                      Text('($msv)', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    ],
                  ),
                  Text(desc, style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)), overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }
}
