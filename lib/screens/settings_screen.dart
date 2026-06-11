import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../helpers/database_helper.dart';
import '../models/device_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(title: 'Settings', showBackButton: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAppInfoCard(),
            const SizedBox(height: 16),
            _buildSection('Data', [
              _buildSettingTile(
                context,
                icon: Icons.add_box_outlined,
                title: 'Add Sample Data',
                subtitle: 'Add sample devices to try the app',
                onTap: () => _addSampleData(context),
              ),
              _buildSettingTile(
                context,
                icon: Icons.delete_sweep,
                title: 'Clear All Data',
                subtitle: 'Delete devices, borrow records, and repairs',
                color: AppTheme.errorColor,
                onTap: () => _clearAllData(context),
              ),
            ]),
            const SizedBox(height: 16),
            _buildSection('Information', [
              _buildSettingTile(
                context,
                icon: Icons.info_outline,
                title: 'About App',
                subtitle: 'School Asset Manager v1.0.0',
                onTap: () => _showAboutDialog(context),
              ),
            ]),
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
            child: const Icon(
              Icons.school_rounded,
              color: Colors.white,
              size: 48,
            ),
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
            'Version 1.0.0',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'School equipment management - 100% offline',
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
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w600, color: color),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
      onTap: onTap,
    );
  }

  Future<void> _addSampleData(BuildContext context) async {
    final confirm = await ConfirmDialog.show(
      context,
      title: 'Add Sample Data',
      content:
          'Add sample devices (projectors, computers, microscopes, and more) to the database?',
      confirmText: 'Add',
    );

    if (confirm == true) {
      final db = DatabaseHelper.instance;

      final sampleDevices = [
        {
          'name': 'Epson EB-X05 Projector',
          'code': 'MC-001',
          'category': Device.categoryClassroom,
          'room_id': 1,
          'quantity': 1,
          'purchase_date': '2024-01-15',
          'price': 12000000.0,
          'status': Device.statusAvailable,
        },
        {
          'name': 'Epson EB-X05 Projector',
          'code': 'MC-002',
          'category': Device.categoryClassroom,
          'room_id': 2,
          'quantity': 1,
          'purchase_date': '2024-01-15',
          'price': 12000000.0,
          'status': Device.statusAvailable,
        },
        {
          'name': 'Samsung 55" TV',
          'code': 'TV-001',
          'category': Device.categoryClassroom,
          'room_id': 1,
          'quantity': 1,
          'purchase_date': '2023-09-01',
          'price': 15000000.0,
          'status': Device.statusInUse,
        },
        {
          'name': 'Marshall Kilburn Speaker',
          'code': 'LO-001',
          'category': Device.categoryClassroom,
          'room_id': 1,
          'quantity': 2,
          'purchase_date': '2023-06-15',
          'price': 5000000.0,
          'status': Device.statusAvailable,
        },
        {
          'name': 'Dell Optiplex Computer',
          'code': 'MT-001',
          'category': Device.categoryIT,
          'room_id': 5,
          'quantity': 20,
          'purchase_date': '2023-08-20',
          'price': 250000000.0,
          'status': Device.statusInUse,
        },
        {
          'name': 'HP LaserJet Printer',
          'code': 'MI-001',
          'category': Device.categoryIT,
          'room_id': 5,
          'quantity': 2,
          'purchase_date': '2023-08-20',
          'price': 8000000.0,
          'status': Device.statusAvailable,
        },
        {
          'name': 'Olympus Microscope',
          'code': 'KHV-001',
          'category': Device.categoryLaboratory,
          'room_id': 3,
          'quantity': 15,
          'purchase_date': '2024-02-10',
          'price': 30000000.0,
          'status': Device.statusAvailable,
        },
        {
          'name': 'Physics Experiment Kit',
          'code': 'BTNVL-001',
          'category': Device.categoryLaboratory,
          'room_id': 3,
          'quantity': 10,
          'purchase_date': '2023-09-01',
          'price': 15000000.0,
          'status': Device.statusInUse,
        },
        {
          'name': 'Chemistry Experiment Kit',
          'code': 'BTNHH-001',
          'category': Device.categoryLaboratory,
          'room_id': 4,
          'quantity': 10,
          'purchase_date': '2023-09-01',
          'price': 20000000.0,
          'status': Device.statusAvailable,
        },
        {
          'name': 'TP-Link Router',
          'code': 'RT-001',
          'category': Device.categoryIT,
          'room_id': 5,
          'quantity': 3,
          'purchase_date': '2023-06-01',
          'price': 3000000.0,
          'status': Device.statusAvailable,
        },
        {
          'name': 'Panasonic Ceiling Fan',
          'code': 'QT-001',
          'category': Device.categoryOther,
          'room_id': 1,
          'quantity': 4,
          'purchase_date': '2022-05-10',
          'price': 4000000.0,
          'status': Device.statusBroken,
        },
        {
          'name': 'Daikin Air Conditioner',
          'code': 'ML-001',
          'category': Device.categoryOther,
          'room_id': 5,
          'quantity': 2,
          'purchase_date': '2023-04-15',
          'price': 20000000.0,
          'status': Device.statusUnderRepair,
        },
        {
          'name': 'Hikvision Camera',
          'code': 'CM-001',
          'category': Device.categoryOther,
          'room_id': null,
          'quantity': 8,
          'purchase_date': '2024-03-01',
          'price': 16000000.0,
          'status': Device.statusAvailable,
        },
        {
          'name': 'Molten Soccer Ball',
          'code': 'BD-001',
          'category': Device.categorySports,
          'room_id': null,
          'quantity': 20,
          'purchase_date': '2024-01-05',
          'price': 2000000.0,
          'status': Device.statusInUse,
        },
        {
          'name': 'Samsung Interactive Board',
          'code': 'BDT-001',
          'category': Device.categoryClassroom,
          'room_id': 2,
          'quantity': 1,
          'purchase_date': '2024-06-01',
          'price': 35000000.0,
          'status': Device.statusDisposed,
        },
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
            const SnackBar(content: Text('Added 15 sample devices!')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e. Sample data may already exist.'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      }
    }
  }

  Future<void> _clearAllData(BuildContext context) async {
    final confirm = await ConfirmDialog.show(
      context,
      title: 'Clear All Data',
      content:
          'Are you sure you want to delete ALL data? This action cannot be undone!',
      confirmText: 'Delete All',
      confirmColor: AppTheme.errorColor,
    );

    if (confirm == true) {
      final dbInstance = await DatabaseHelper.instance.database;
      await dbInstance.delete('borrows');
      await dbInstance.delete('repairs');
      await dbInstance.delete('devices');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All device data cleared')),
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
            Text('Version: 1.0.0'),
            SizedBox(height: 8),
            Text(
              'A school equipment management app that works completely offline.\n\n'
              '✓ Manage devices and equipment\n'
              '✓ Manage rooms\n'
              '✓ Borrow and return devices\n'
              '✓ Track repairs\n'
              '✓ View chart statistics\n'
              '✓ 100% offline - no internet required',
              style: TextStyle(fontSize: 13, height: 1.5),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
