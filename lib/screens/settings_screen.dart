import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../helpers/database_helper.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(
        title: 'Cài đặt',
        showBackButton: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAppInfoCard(),
            const SizedBox(height: 16),
            _buildSection(
              'Dữ liệu',
              [
                _buildSettingTile(
                  context,
                  icon: Icons.add_box_outlined,
                  title: 'Thêm dữ liệu mẫu',
                  subtitle: 'Thêm một số thiết bị mẫu để trải nghiệm',
                  onTap: () => _addSampleData(context),
                ),
                _buildSettingTile(
                  context,
                  icon: Icons.delete_sweep,
                  title: 'Xóa toàn bộ dữ liệu',
                  subtitle: 'Xóa hết thiết bị, phiếu mượn, sửa chữa',
                  color: AppTheme.errorColor,
                  onTap: () => _clearAllData(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSection(
              'Thông tin',
              [
                _buildSettingTile(
                  context,
                  icon: Icons.info_outline,
                  title: 'Về ứng dụng',
                  subtitle: 'School Asset Manager v1.0.0',
                  onTap: () => _showAboutDialog(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppTheme.headerGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        boxShadow: AppTheme.elevatedShadow,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.school_rounded, color: Colors.white, size: 48),
          ),
          const SizedBox(height: 16),
          const Text(
            'School Asset Manager',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Phiên bản 1.0.0',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Quản lý thiết bị trường học - Offline 100%',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSettingTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? color,
  }) {
    final c = color ?? AppTheme.primaryColor;
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: c, size: 22),
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: color)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
      onTap: onTap,
    );
  }

  Future<void> _addSampleData(BuildContext context) async {
    final confirm = await ConfirmDialog.show(
      context,
      title: 'Thêm dữ liệu mẫu',
      content: 'Thêm một số thiết bị mẫu (máy chiếu, máy tính, kính hiển vi...) vào cơ sở dữ liệu?',
      confirmText: 'Thêm',
    );

    if (confirm == true) {
      final db = DatabaseHelper.instance;

      final sampleDevices = [
        {'name': 'Máy chiếu Epson EB-X05', 'code': 'MC-001', 'category': 'Thiết bị phòng học', 'room_id': 1, 'quantity': 1, 'purchase_date': '2024-01-15', 'price': 12000000.0, 'status': 'Hoạt động tốt'},
        {'name': 'Máy chiếu Epson EB-X05', 'code': 'MC-002', 'category': 'Thiết bị phòng học', 'room_id': 2, 'quantity': 1, 'purchase_date': '2024-01-15', 'price': 12000000.0, 'status': 'Hoạt động tốt'},
        {'name': 'Tivi Samsung 55"', 'code': 'TV-001', 'category': 'Thiết bị phòng học', 'room_id': 1, 'quantity': 1, 'purchase_date': '2023-09-01', 'price': 15000000.0, 'status': 'Đang sử dụng'},
        {'name': 'Loa Marshall Kilburn', 'code': 'LO-001', 'category': 'Thiết bị phòng học', 'room_id': 1, 'quantity': 2, 'purchase_date': '2023-06-15', 'price': 5000000.0, 'status': 'Hoạt động tốt'},
        {'name': 'Máy tính Dell Optiplex', 'code': 'MT-001', 'category': 'Thiết bị tin học', 'room_id': 5, 'quantity': 20, 'purchase_date': '2023-08-20', 'price': 250000000.0, 'status': 'Đang sử dụng'},
        {'name': 'Máy in HP LaserJet', 'code': 'MI-001', 'category': 'Thiết bị tin học', 'room_id': 5, 'quantity': 2, 'purchase_date': '2023-08-20', 'price': 8000000.0, 'status': 'Hoạt động tốt'},
        {'name': 'Kính hiển vi Olympus', 'code': 'KHV-001', 'category': 'Thiết bị phòng thí nghiệm', 'room_id': 3, 'quantity': 15, 'purchase_date': '2024-02-10', 'price': 30000000.0, 'status': 'Hoạt động tốt'},
        {'name': 'Bộ thí nghiệm Vật lý', 'code': 'BTNVL-001', 'category': 'Thiết bị phòng thí nghiệm', 'room_id': 3, 'quantity': 10, 'purchase_date': '2023-09-01', 'price': 15000000.0, 'status': 'Đang sử dụng'},
        {'name': 'Bộ thí nghiệm Hóa học', 'code': 'BTNHH-001', 'category': 'Thiết bị phòng thí nghiệm', 'room_id': 4, 'quantity': 10, 'purchase_date': '2023-09-01', 'price': 20000000.0, 'status': 'Hoạt động tốt'},
        {'name': 'Router TP-Link', 'code': 'RT-001', 'category': 'Thiết bị tin học', 'room_id': 5, 'quantity': 3, 'purchase_date': '2023-06-01', 'price': 3000000.0, 'status': 'Hoạt động tốt'},
        {'name': 'Quạt trần Panasonic', 'code': 'QT-001', 'category': 'Thiết bị khác', 'room_id': 1, 'quantity': 4, 'purchase_date': '2022-05-10', 'price': 4000000.0, 'status': 'Hỏng'},
        {'name': 'Máy lạnh Daikin', 'code': 'ML-001', 'category': 'Thiết bị khác', 'room_id': 5, 'quantity': 2, 'purchase_date': '2023-04-15', 'price': 20000000.0, 'status': 'Đang sửa chữa'},
        {'name': 'Camera Hikvision', 'code': 'CM-001', 'category': 'Thiết bị khác', 'room_id': null, 'quantity': 8, 'purchase_date': '2024-03-01', 'price': 16000000.0, 'status': 'Hoạt động tốt'},
        {'name': 'Bóng đá Molten', 'code': 'BD-001', 'category': 'Thiết bị thể thao', 'room_id': null, 'quantity': 20, 'purchase_date': '2024-01-05', 'price': 2000000.0, 'status': 'Đang sử dụng'},
        {'name': 'Bảng điện tử Samsung', 'code': 'BDT-001', 'category': 'Thiết bị phòng học', 'room_id': 2, 'quantity': 1, 'purchase_date': '2024-06-01', 'price': 35000000.0, 'status': 'Thanh lý'},
      ];

      try {
        for (final d in sampleDevices) {
          final device = {
            'name': d['name'],
            'code': d['code'],
            'category': d['category'],
            'room_id': d['room_id'],
            'quantity': d['quantity'],
            'purchase_date': d['purchase_date'],
            'price': d['price'],
            'status': d['status'],
          };
          final dbInstance = await db.database;
          await dbInstance.insert('devices', device);
        }

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã thêm 15 thiết bị mẫu!')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Lỗi: $e. Có thể dữ liệu mẫu đã tồn tại.'), backgroundColor: AppTheme.errorColor),
          );
        }
      }
    }
  }

  Future<void> _clearAllData(BuildContext context) async {
    final confirm = await ConfirmDialog.show(
      context,
      title: 'Xóa toàn bộ dữ liệu',
      content: 'Bạn có chắc chắn muốn xóa TẤT CẢ dữ liệu? Hành động này không thể hoàn tác!',
      confirmText: 'Xóa hết',
      confirmColor: AppTheme.errorColor,
    );

    if (confirm == true) {
      final dbInstance = await DatabaseHelper.instance.database;
      await dbInstance.delete('borrows');
      await dbInstance.delete('repairs');
      await dbInstance.delete('devices');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xóa toàn bộ dữ liệu thiết bị')),
        );
      }
    }
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.school_rounded, color: AppTheme.primaryColor),
            SizedBox(width: 12),
            Text('School Asset Manager'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Phiên bản: 1.0.0'),
            SizedBox(height: 8),
            Text(
              'Ứng dụng quản lý thiết bị trường học, hoạt động hoàn toàn offline.\n\n'
              '✓ Quản lý thiết bị, máy móc\n'
              '✓ Quản lý phòng học\n'
              '✓ Mượn – Trả thiết bị\n'
              '✓ Theo dõi sửa chữa\n'
              '✓ Thống kê biểu đồ\n'
              '✓ Offline 100% - Không cần internet',
              style: TextStyle(fontSize: 13, height: 1.5),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
}
