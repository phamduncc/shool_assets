import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../helpers/database_helper.dart';
import '../models/repair_model.dart';
import '../models/device_model.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

class RepairScreen extends StatefulWidget {
  const RepairScreen({super.key});

  @override
  State<RepairScreen> createState() => _RepairScreenState();
}

class _RepairScreenState extends State<RepairScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Repair> _activeRepairs = [];
  List<Repair> _allRepairs = [];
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
    final active = await DatabaseHelper.instance.getActiveRepairs();
    final all = await DatabaseHelper.instance.getAllRepairs();
    final devices = await DatabaseHelper.instance.getAllDevices();
    setState(() {
      _activeRepairs = active;
      _allRepairs = all;
      _devices = devices;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Repairs',
        showBackButton: false,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'In Progress (${_activeRepairs.length})'),
            Tab(text: 'All (${_allRepairs.length})'),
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
                _buildRepairList(_activeRepairs),
                _buildRepairList(_allRepairs),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildRepairList(List<Repair> repairs) {
    if (repairs.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.build,
        title: 'No repair requests',
        subtitle: 'Tap + to add a new repair request',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        itemCount: repairs.length,
        itemBuilder: (context, index) {
          return _buildRepairCard(repairs[index]);
        },
      ),
    );
  }

  Widget _buildRepairCard(Repair repair) {
    final formatter = NumberFormat('#,###', 'en_US');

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
          onTap: () => _showRepairDetail(repair),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.getStatusColor(
                      repair.status,
                    ).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    repair.status == Repair.statusCompleted
                        ? Icons.check_circle
                        : Icons.build,
                    color: AppTheme.getStatusColor(repair.status),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        repair.deviceName ?? 'Device #${repair.deviceId}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        repair.problem,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            'Reported: ${repair.reportDate}',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          if (repair.cost != null) ...[
                            const SizedBox(width: 12),
                            Text(
                              '${formatter.format(repair.cost)} VND',
                              style: const TextStyle(
                                color: AppTheme.warningColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: repair.status),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showRepairDetail(Repair repair) {
    final formatter = NumberFormat('#,###', 'en_US');

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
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
                      color: AppTheme.warningColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.build,
                      color: AppTheme.warningColor,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          repair.deviceName ?? 'Device #${repair.deviceId}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (repair.deviceCode != null)
                          Text(
                            'Code: ${repair.deviceCode}',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  StatusBadge(status: repair.status),
                ],
              ),
              const SizedBox(height: 20),
              _buildInfoRow(
                Icons.calendar_today,
                'Report Date',
                repair.reportDate,
              ),
              _buildInfoRow(
                Icons.description,
                'Issue Description',
                repair.problem,
              ),
              if (repair.repairPerson != null)
                _buildInfoRow(Icons.person, 'Technician', repair.repairPerson!),
              if (repair.cost != null)
                _buildInfoRow(
                  Icons.attach_money,
                  'Cost',
                  '${formatter.format(repair.cost)} VND',
                ),
              if (repair.finishDate != null)
                _buildInfoRow(
                  Icons.event_available,
                  'Completion Date',
                  repair.finishDate!,
                ),
              const SizedBox(height: 20),
              if (repair.status != Repair.statusCompleted)
                Row(
                  children: [
                    if (repair.status == Repair.statusPending)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              _updateStatus(repair, Repair.statusInRepair),
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Start Repair'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.infoColor,
                          ),
                        ),
                      ),
                    if (repair.status == Repair.statusPending)
                      const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _markCompleted(repair),
                        icon: const Icon(Icons.check),
                        label: const Text('Complete'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.successColor,
                        ),
                      ),
                    ),
                  ],
                ),
              if (repair.status == Repair.statusCompleted)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _deleteRepair(repair),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppTheme.textSecondary),
          const SizedBox(width: 12),
          Text(
            '$label:',
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateStatus(Repair repair, String newStatus) async {
    final updated = repair.copyWith(status: newStatus);
    await DatabaseHelper.instance.updateRepair(updated);
    if (mounted) {
      Navigator.pop(context);
      _loadData();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Status updated: $newStatus')));
    }
  }

  Future<void> _markCompleted(Repair repair) async {
    final costController = TextEditingController(
      text: repair.cost?.toString() ?? '',
    );
    final personController = TextEditingController(
      text: repair.repairPerson ?? '',
    );

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Complete Repair'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: personController,
                decoration: const InputDecoration(labelText: 'Technician'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: costController,
                decoration: const InputDecoration(labelText: 'Cost (VND)'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, {
                'person': personController.text.trim(),
                'cost': costController.text.trim(),
              }),
              child: const Text('Complete'),
            ),
          ],
        );
      },
    );

    if (result != null) {
      final updated = repair.copyWith(
        status: Repair.statusCompleted,
        finishDate: DateFormat('yyyy-MM-dd').format(DateTime.now()),
        repairPerson: result['person'].isNotEmpty ? result['person'] : null,
        cost: result['cost'].isNotEmpty
            ? double.tryParse(result['cost'])
            : null,
      );
      await DatabaseHelper.instance.updateRepair(updated);
      if (mounted) {
        Navigator.pop(context);
        _loadData();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Repair completed')));
      }
    }
  }

  Future<void> _deleteRepair(Repair repair) async {
    final confirm = await ConfirmDialog.show(
      context,
      title: 'Delete Repair Record',
      content: 'Are you sure you want to delete this repair record?',
      confirmText: 'Delete',
      confirmColor: AppTheme.errorColor,
    );

    if (confirm == true && repair.id != null) {
      await DatabaseHelper.instance.deleteRepair(repair.id!);
      if (mounted) {
        Navigator.pop(context);
        _loadData();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Repair record deleted')));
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

    final problemController = TextEditingController();
    final personController = TextEditingController();
    final costController = TextEditingController();
    int? selectedDeviceId = _devices.first.id;
    String? reportDate;
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Report Repair'),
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
                        controller: problemController,
                        decoration: const InputDecoration(
                          labelText: 'Issue Description *',
                        ),
                        maxLines: 3,
                        validator: (v) => v?.isEmpty ?? true
                            ? 'Please describe the issue'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) {
                            setDialogState(() {
                              reportDate = DateFormat(
                                'yyyy-MM-dd',
                              ).format(date);
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Report Date',
                            suffixIcon: Icon(Icons.calendar_today),
                          ),
                          child: Text(
                            reportDate ??
                                DateFormat('yyyy-MM-dd').format(DateTime.now()),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: personController,
                        decoration: const InputDecoration(
                          labelText: 'Technician',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: costController,
                        decoration: const InputDecoration(
                          labelText: 'Estimated Cost (VND)',
                        ),
                        keyboardType: TextInputType.number,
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
                      final repair = Repair(
                        deviceId: selectedDeviceId!,
                        reportDate:
                            reportDate ??
                            DateFormat('yyyy-MM-dd').format(DateTime.now()),
                        problem: problemController.text.trim(),
                        repairPerson: personController.text.trim().isEmpty
                            ? null
                            : personController.text.trim(),
                        cost: costController.text.isNotEmpty
                            ? double.tryParse(costController.text)
                            : null,
                        status: Repair.statusPending,
                      );

                      try {
                        await DatabaseHelper.instance.insertRepair(repair);
                        if (!context.mounted) {
                          return;
                        }
                        final messenger = ScaffoldMessenger.of(context);
                        Navigator.pop(context);
                        _loadData();
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Repair record created'),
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
