import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../helpers/database_helper.dart';
import '../models/borrow_model.dart';
import '../models/device_model.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

class BorrowScreen extends StatefulWidget {
  const BorrowScreen({super.key});

  @override
  State<BorrowScreen> createState() => _BorrowScreenState();
}

class _BorrowScreenState extends State<BorrowScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Borrow> _activeBorrows = [];
  List<Borrow> _historyBorrows = [];
  List<Device> _devices = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final active = await DatabaseHelper.instance.getActiveBorrows();
    final history = await DatabaseHelper.instance.getBorrowHistory();
    final devices = await DatabaseHelper.instance.getAllDevices();
    setState(() {
      _activeBorrows = active;
      _historyBorrows = history;
      _devices = devices;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Borrow & Return',
        showBackButton: false,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Borrowed (${_activeBorrows.length})'),
            Tab(text: 'History (${_historyBorrows.length})'),
          ],
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorWeight: 3,
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildBorrowList(_activeBorrows, isActive: true),
                _buildBorrowList(_historyBorrows, isActive: false),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBorrowList(List<Borrow> borrows, {required bool isActive}) {
    if (borrows.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.swap_horiz,
        title: isActive ? 'No borrow records' : 'No history yet',
        subtitle: isActive
            ? 'Tap + to create a new borrow record'
            : 'Borrow and return history will appear here',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        itemCount: borrows.length,
        itemBuilder: (context, index) {
          return _buildBorrowCard(borrows[index], isActive: isActive);
        },
      ),
    );
  }

  Widget _buildBorrowCard(Borrow borrow, {required bool isActive}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          onTap: () => _showBorrowDetail(borrow, isActive: isActive),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.getStatusColor(
                      borrow.status,
                    ).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    borrow.status == Borrow.statusBorrowed
                        ? Icons.swap_horiz
                        : Icons.check_circle,
                    color: AppTheme.getStatusColor(borrow.status),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        borrow.deviceName ?? 'Device #${borrow.deviceId}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.person,
                            size: 14,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            borrow.teacherName,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.numbers,
                            size: 14,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Qty: ${borrow.quantity}',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Borrowed: ${borrow.borrowDate}',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: borrow.status),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showBorrowDetail(Borrow borrow, {required bool isActive}) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.getStatusColor(
                        borrow.status,
                      ).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.swap_horiz,
                      color: AppTheme.accentColor,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          borrow.deviceName ?? 'Device #${borrow.deviceId}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (borrow.deviceCode != null)
                          Text(
                            'Code: ${borrow.deviceCode}',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  StatusBadge(status: borrow.status),
                ],
              ),
              const SizedBox(height: 20),
              _buildInfoRow(Icons.person, 'Teacher', borrow.teacherName),
              _buildInfoRow(Icons.numbers, 'Quantity', '${borrow.quantity}'),
              _buildInfoRow(
                Icons.calendar_today,
                'Borrow Date',
                borrow.borrowDate,
              ),
              if (borrow.returnDate != null)
                _buildInfoRow(
                  Icons.event_available,
                  'Return Date',
                  borrow.returnDate!,
                ),
              const SizedBox(height: 20),
              if (isActive)
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _returnDevice(borrow),
                        icon: const Icon(Icons.check),
                        label: const Text('Return Device'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.successColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _markLateReturn(borrow),
                        icon: const Icon(Icons.warning),
                        label: const Text('Mark Overdue'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.warningColor,
                        ),
                      ),
                    ),
                  ],
                ),
              if (!isActive)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _deleteBorrow(borrow),
                    icon: const Icon(Icons.delete),
                    label: const Text('Delete'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.errorColor,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.textSecondary),
          const SizedBox(width: 12),
          Text(
            '$label:',
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Future<void> _returnDevice(Borrow borrow) async {
    final now = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final updated = borrow.copyWith(
      returnDate: now,
      status: Borrow.statusReturned,
    );
    await DatabaseHelper.instance.updateBorrow(updated);
    if (mounted) {
      Navigator.pop(context);
      _loadData();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Device returned successfully')),
      );
    }
  }

  Future<void> _markLateReturn(Borrow borrow) async {
    final now = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final updated = borrow.copyWith(
      returnDate: now,
      status: Borrow.statusOverdue,
    );
    await DatabaseHelper.instance.updateBorrow(updated);
    if (mounted) {
      Navigator.pop(context);
      _loadData();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Marked as overdue')));
    }
  }

  Future<void> _deleteBorrow(Borrow borrow) async {
    final confirm = await ConfirmDialog.show(
      context,
      title: 'Delete Borrow Record',
      content: 'Are you sure you want to delete this borrow record?',
      confirmText: 'Delete',
      confirmColor: AppTheme.errorColor,
    );

    if (confirm == true && borrow.id != null) {
      await DatabaseHelper.instance.deleteBorrow(borrow.id!);
      if (mounted) {
        Navigator.pop(context);
        _loadData();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Borrow record deleted')));
      }
    }
  }

  Future<void> _showAddDialog() async {
    if (_devices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No devices yet. Please add a device first.'),
        ),
      );
      return;
    }

    final teacherController = TextEditingController();
    final quantityController = TextEditingController(text: '1');
    int? selectedDeviceId = _devices.first.id;
    String? borrowDate;
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Create Borrow Record'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<int?>(
                        initialValue: selectedDeviceId,
                        decoration: const InputDecoration(
                          labelText: 'Device *',
                        ),
                        items: _devices.map((device) {
                          return DropdownMenuItem<int?>(
                            value: device.id,
                            child: Text('${device.name} (${device.code})'),
                          );
                        }).toList(),
                        onChanged: (val) =>
                            setDialogState(() => selectedDeviceId = val),
                        validator: (v) =>
                            v == null ? 'Please select a device' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: teacherController,
                        decoration: const InputDecoration(
                          labelText: 'Teacher Name *',
                        ),
                        validator: (v) => v?.isEmpty ?? true
                            ? 'Please enter a teacher name'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: quantityController,
                        decoration: const InputDecoration(
                          labelText: 'Quantity',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v?.isEmpty ?? true) {
                            return 'Please enter a quantity';
                          }
                          if (int.tryParse(v!) == null || int.parse(v) < 1) {
                            return 'Invalid quantity';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now().add(
                              const Duration(days: 365),
                            ),
                          );
                          if (date != null) {
                            setDialogState(() {
                              borrowDate = DateFormat(
                                'yyyy-MM-dd',
                              ).format(date);
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Borrow Date',
                            suffixIcon: Icon(Icons.calendar_today),
                          ),
                          child: Text(
                            borrowDate ??
                                DateFormat('yyyy-MM-dd').format(DateTime.now()),
                            style: TextStyle(
                              color: borrowDate != null
                                  ? AppTheme.textPrimary
                                  : AppTheme.textHint,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      final borrow = Borrow(
                        deviceId: selectedDeviceId!,
                        teacherName: teacherController.text.trim(),
                        quantity: int.parse(quantityController.text),
                        borrowDate:
                            borrowDate ??
                            DateFormat('yyyy-MM-dd').format(DateTime.now()),
                        status: Borrow.statusBorrowed,
                      );

                      try {
                        await DatabaseHelper.instance.insertBorrow(borrow);
                        if (!context.mounted) {
                          return;
                        }
                        final messenger = ScaffoldMessenger.of(context);
                        Navigator.pop(context);
                        _loadData();
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Borrow record created'),
                          ),
                        );
                      } catch (e) {
                        if (!context.mounted) {
                          return;
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error: $e'),
                            backgroundColor: AppTheme.errorColor,
                          ),
                        );
                      }
                    }
                  },
                  child: const Text('Create Record'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
