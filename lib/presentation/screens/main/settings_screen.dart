import '../../../core/utils/snack_bar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/simple_notification_provider.dart';
import '../../../data/models/notification_settings.dart';
import '../../../core/utils/theme_config.dart';
import '../../../core/utils/navigation_helper.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    ThemeConfig.loadThemePreference();
    _initializeNotifications();
  }

  void _initializeNotifications() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final notificationProvider = Provider.of<SimpleNotificationProvider>(
      context,
      listen: false,
    );

    if (authProvider.user != null) {
      await notificationProvider.initializeNotifications(authProvider.user!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cài đặt'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          _buildProfileSection(),

          SizedBox(height: 24.h),

          _buildAppSettingsSection(),

          SizedBox(height: 24.h),

          _buildNotificationSection(),

          SizedBox(height: 24.h),

          _buildDataManagementSection(),

          SizedBox(height: 24.h),

          _buildAboutSection(),

          SizedBox(height: 24.h),

          _buildLogoutSection(),
        ],
      ),
    );
  }

  Widget _buildProfileSection() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.user;
        return Card(
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30.r,
                  backgroundColor: Theme.of(context).primaryColor,
                  child: Text(
                    user?.displayName?.isNotEmpty == true
                        ? user!.displayName![0].toUpperCase()
                        : 'U',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.displayName ?? 'Người dùng',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        user?.email ?? '',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey[600],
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
    );
  }

  Widget _buildAppSettingsSection() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Text(
              'Cài đặt ứng dụng',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
          ),

          _buildSettingTile(
            icon: Icons.language,
            title: 'Ngôn ngữ',
            subtitle: 'Tiếng Việt',
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              SnackBarHelper.showMessage(
                'Tính năng ngôn ngữ sẽ được triển khai',
              );
            },
          ),
          _buildSettingTile(
            icon: Icons.currency_exchange,
            title: 'Đơn vị tiền tệ',
            subtitle: 'Việt Nam Đồng (₫)',
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              SnackBarHelper.showMessage(
                'Tính năng đơn vị tiền tệ sẽ được triển khai',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationSection() {
    return Consumer<SimpleNotificationProvider>(
      builder: (context, notificationProvider, child) {
        final settings = notificationProvider.settings;

        if (settings == null) {
          return Card(
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: const Center(child: CircularProgressIndicator()),
            ),
          );
        }

        return Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Row(
                  children: [
                    Text(
                      'Thông báo',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              _buildSettingTile(
                icon: Icons.notifications,
                title: 'Thông báo chi tiêu',
                subtitle: 'Nhắc nhở ghi lại chi tiêu hàng ngày',
                trailing: Switch(
                  value: settings.dailyReminderEnabled,
                  onChanged: (value) {
                    notificationProvider.updateDailyReminder(value);
                  },
                ),
              ),
              _buildSettingTile(
                icon: Icons.schedule,
                title: 'Thời gian nhắc nhở',
                subtitle: notificationProvider.getReminderTimeDisplayText(),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  _showTimePicker(notificationProvider);
                },
              ),
              _buildSettingTile(
                icon: Icons.account_balance_wallet,
                title: 'Cảnh báo ngân sách',
                subtitle: notificationProvider.getThresholdDisplayText(
                  settings.budgetAlertThreshold,
                ),
                trailing: Switch(
                  value: settings.budgetAlertEnabled,
                  onChanged: (value) {
                    notificationProvider.updateBudgetAlert(value);
                  },
                ),
              ),
              _buildSettingTile(
                icon: Icons.tune,
                title: 'Ngưỡng cảnh báo',
                subtitle: '${settings.budgetAlertThreshold.toInt()}% ngân sách',
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  _showThresholdPicker(notificationProvider, settings);
                },
              ),
              _buildSettingTile(
                icon: Icons.analytics,
                title: 'Tóm tắt tuần',
                subtitle: 'Báo cáo chi tiêu hàng tuần',
                trailing: Switch(
                  value: settings.weeklySummaryEnabled,
                  onChanged: (value) {
                    notificationProvider.updateWeeklySummary(value);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDataManagementSection() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Text(
              'Quản lý dữ liệu',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
          ),
          _buildSettingTile(
            icon: Icons.backup,
            title: 'Sao lưu dữ liệu',
            subtitle: 'Lưu trữ dữ liệu lên đám mây',
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showBackupDialog();
            },
          ),
          _buildSettingTile(
            icon: Icons.download,
            title: 'Xuất dữ liệu',
            subtitle: 'Tải xuống dữ liệu chi tiêu',
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _exportData();
            },
          ),
          _buildSettingTile(
            icon: Icons.delete_forever,
            title: 'Xóa dữ liệu',
            subtitle: 'Xóa tất cả dữ liệu chi tiêu',
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showDeleteDataDialog();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Text(
              'Thông tin',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
          ),
          _buildSettingTile(
            icon: Icons.info,
            title: 'Phiên bản',
            subtitle: '1.0.0',
            trailing: null,
          ),
          _buildSettingTile(
            icon: Icons.help,
            title: 'Trợ giúp & Hỗ trợ',
            subtitle: 'Hướng dẫn sử dụng ứng dụng',
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showHelpDialog();
            },
          ),
          _buildSettingTile(
            icon: Icons.privacy_tip,
            title: 'Chính sách bảo mật',
            subtitle: 'Quyền riêng tư và bảo mật',
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showPrivacyPolicy();
            },
          ),
          _buildSettingTile(
            icon: Icons.description,
            title: 'Điều khoản sử dụng',
            subtitle: 'Điều khoản và điều kiện',
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showTermsOfService();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutSection() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Card(
          child: _buildSettingTile(
            icon: Icons.logout,
            title: 'Đăng xuất',
            subtitle: 'Đăng xuất khỏi tài khoản',
            trailing: null,
            iconColor: Colors.red,
            titleColor: Colors.red,
            onTap: () {
              _showLogoutDialog(authProvider);
            },
          ),
        );
      },
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color? iconColor,
    Color? titleColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? Theme.of(context).primaryColor),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
          color: titleColor,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
      ),
      trailing: trailing,
      onTap: onTap,
    );
  }

  void _showTimePicker(SimpleNotificationProvider notificationProvider) {
    final settings = notificationProvider.settings;
    if (settings == null) return;

    showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.reminderHour,
        minute: settings.reminderMinute,
      ),
    ).then((time) {
      if (time != null) {
        notificationProvider.updateReminderTime(time.hour, time.minute);
        SnackBarHelper.showMessage(
          // ignore: use_build_context_synchronously
          'Thời gian nhắc nhở đã được đặt: ${time.format(context)}',
        );
      }
    });
  }

  void _showThresholdPicker(
    SimpleNotificationProvider notificationProvider,
    NotificationSettings settings,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ngưỡng cảnh báo ngân sách'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Chọn ngưỡng cảnh báo (${settings.budgetAlertThreshold.toInt()}%)',
            ),
            Slider(
              value: settings.budgetAlertThreshold,
              min: 50.0,
              max: 95.0,
              divisions: 9,
              label: '${settings.budgetAlertThreshold.toInt()}%',
              onChanged: (value) {
                setState(() {
                  notificationProvider.updateBudgetAlertThreshold(value);
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showBackupDialog() {
    SnackBarHelper.showMessage('Tính năng sao lưu dữ liệu sẽ được triển khai');
  }

  void _exportData() {
    SnackBarHelper.showMessage('Tính năng xuất dữ liệu sẽ được triển khai');
  }

  void _showDeleteDataDialog() {
    SnackBarHelper.showMessage('Tính năng xóa dữ liệu sẽ được triển khai');
  }

  void _showHelpDialog() {
    SnackBarHelper.showMessage(
      'Tính năng trợ giúp & hỗ trợ sẽ được triển khai',
    );
  }

  void _showPrivacyPolicy() {
    SnackBarHelper.showMessage(
      'Tính năng chính sách bảo mật sẽ được triển khai',
    );
  }

  void _showTermsOfService() {
    SnackBarHelper.showMessage(
      'Tính năng điều khoản sử dụng sẽ được triển khai',
    );
  }

  void _showLogoutDialog(AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await authProvider.signOut();
              if (mounted) {
                // ignore: use_build_context_synchronously
                NavigationHelper.navigateToSplash(context);
              }
            },
            child: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
