import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../helpers/database_helper.dart';
import '../models/device_model.dart';
import '../models/room_model.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key});

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  List<Device> _devices = [];
  List<Device> _filteredDevices = [];
  List<Room> _rooms = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String? _selectedCategory;
  int? _selectedRoomId;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final devices = await DatabaseHelper.instance.getAllDevices();
    final rooms = await DatabaseHelper.instance.getAllRooms();
    setState(() {
      _devices = devices;
      _rooms = rooms;
      _filterDevices();
      _isLoading = false;
    });
  }

  void _filterDevices() {
    _filteredDevices = _devices.where((device) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          device.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          device.code.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory =
          _selectedCategory == null || device.category == _selectedCategory;
      final matchesRoom =
          _selectedRoomId == null || device.roomId == _selectedRoomId;
      return matchesSearch && matchesCategory && matchesRoom;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Devices',
        showBackButton: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterSheet,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SearchBarWidget(
                  hintText: 'Search devices...',
                  controller: _searchController,
                  onChanged: (query) {
                    setState(() {
                      _searchQuery = query;
                      _filterDevices();
                    });
                  },
                ),
                if (_selectedCategory != null || _selectedRoomId != null)
                  _buildActiveFilters(),
                Expanded(
                  child: _filteredDevices.isEmpty
                      ? EmptyStateWidget(
                          icon: Icons.devices,
                          title: 'No devices yet',
                          subtitle: 'Tap + to add a new device',
                          actionLabel: 'Add Device',
                          onAction: () => _showAddEditDialog(),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadData,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                            itemCount: _filteredDevices.length,
                            itemBuilder: (context, index) {
                              return _buildDeviceCard(_filteredDevices[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildActiveFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          if (_selectedCategory != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Chip(
                label: Text(
                  _selectedCategory!,
                  style: const TextStyle(fontSize: 12),
                ),
                deleteIcon: const Icon(Icons.close, size: 16),
                onDeleted: () {
                  setState(() {
                    _selectedCategory = null;
                    _filterDevices();
                  });
                },
                backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          if (_selectedRoomId != null)
            Chip(
              label: Text(
                _rooms
                    .firstWhere(
                      (r) => r.id == _selectedRoomId,
                      orElse: () => Room(roomName: '', roomCode: ''),
                    )
                    .roomName,
                style: const TextStyle(fontSize: 12),
              ),
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: () {
                setState(() {
                  _selectedRoomId = null;
                  _filterDevices();
                });
              },
              backgroundColor: AppTheme.accentColor.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDeviceCard(Device device) {
    final room = device.roomId != null
        ? _rooms.firstWhere(
            (r) => r.id == device.roomId,
            orElse: () => Room(roomName: 'Unknown', roomCode: ''),
          )
        : null;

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
          onTap: () => _showDetailSheet(device, room),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.getStatusColor(
                      device.status,
                    ).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    AppTheme.getCategoryIcon(device.category),
                    color: AppTheme.getStatusColor(device.status),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        device.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${device.code} • Qty: ${device.quantity}',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      if (room != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            room.roomName,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                StatusBadge(status: device.status),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        String? tempCategory = _selectedCategory;
        int? tempRoomId = _selectedRoomId;

        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filters',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setSheetState(() {
                            tempCategory = null;
                            tempRoomId = null;
                          });
                        },
                        child: const Text('Clear filters'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Device Type',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: Device.categories.map((cat) {
                      final isSelected = tempCategory == cat;
                      return FilterChip(
                        label: Text(cat),
                        selected: isSelected,
                        onSelected: (selected) {
                          setSheetState(() {
                            tempCategory = selected ? cat : null;
                          });
                        },
                        selectedColor: AppTheme.primaryColor.withValues(
                          alpha: 0.15,
                        ),
                        checkmarkColor: AppTheme.primaryColor,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Room',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _rooms.map((room) {
                      final isSelected = tempRoomId == room.id;
                      return FilterChip(
                        label: Text(room.roomName),
                        selected: isSelected,
                        onSelected: (selected) {
                          setSheetState(() {
                            tempRoomId = selected ? room.id : null;
                          });
                        },
                        selectedColor: AppTheme.accentColor.withValues(
                          alpha: 0.15,
                        ),
                        checkmarkColor: AppTheme.accentColor,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _selectedCategory = tempCategory;
                          _selectedRoomId = tempRoomId;
                          _filterDevices();
                        });
                        Navigator.pop(context);
                      },
                      child: const Text('Apply'),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showDetailSheet(Device device, Room? room) {
    final formatter = NumberFormat('#,###', 'en_US');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),
              child: Column(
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
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.getStatusColor(
                            device.status,
                          ).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          AppTheme.getCategoryIcon(device.category),
                          color: AppTheme.getStatusColor(device.status),
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              device.name,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Code: ${device.code}',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      StatusBadge(status: device.status),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildDetailRow(Icons.category, 'Type', device.category),
                  _buildDetailRow(
                    Icons.meeting_room,
                    'Room',
                    room?.roomName ?? 'Unassigned',
                  ),
                  _buildDetailRow(
                    Icons.numbers,
                    'Quantity',
                    '${device.quantity}',
                  ),
                  if (device.purchaseDate != null)
                    _buildDetailRow(
                      Icons.calendar_today,
                      'Purchase Date',
                      device.purchaseDate!,
                    ),
                  if (device.price != null)
                    _buildDetailRow(
                      Icons.attach_money,
                      'Value',
                      '${formatter.format(device.price)} VND',
                    ),
                  if (device.note != null && device.note!.isNotEmpty)
                    _buildDetailRow(Icons.note, 'Notes', device.note!),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _showAddEditDialog(device: device);
                          },
                          icon: const Icon(Icons.edit),
                          label: const Text('Edit'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _deleteDevice(device),
                          icon: const Icon(Icons.delete),
                          label: const Text('Delete'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.errorColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.textSecondary),
          const SizedBox(width: 12),
          Text(
            '$label:',
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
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

  Future<void> _showAddEditDialog({Device? device}) async {
    final isEdit = device != null;
    final nameController = TextEditingController(text: device?.name ?? '');
    final codeController = TextEditingController(text: device?.code ?? '');
    final quantityController = TextEditingController(
      text: device?.quantity.toString() ?? '1',
    );
    final priceController = TextEditingController(
      text: device?.price?.toString() ?? '',
    );
    final noteController = TextEditingController(text: device?.note ?? '');

    String selectedCategory = device?.category ?? Device.categories.first;
    int? selectedRoomId = device?.roomId;
    String selectedStatus = device?.status ?? Device.statuses.first;
    String? selectedDate = device?.purchaseDate;

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEdit ? 'Edit Device' : 'Add Device'),
              content: SizedBox(
                width: double.maxFinite,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Device Name *',
                          ),
                          validator: (v) =>
                              v?.isEmpty ?? true ? 'Please enter a name' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: codeController,
                          decoration: const InputDecoration(
                            labelText: 'Device Code *',
                          ),
                          validator: (v) =>
                              v?.isEmpty ?? true ? 'Please enter a code' : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: selectedCategory,
                          decoration: const InputDecoration(
                            labelText: 'Device Type',
                          ),
                          items: Device.categories.map((cat) {
                            return DropdownMenuItem(
                              value: cat,
                              child: Text(cat),
                            );
                          }).toList(),
                          onChanged: (val) =>
                              setDialogState(() => selectedCategory = val!),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<int?>(
                          initialValue: selectedRoomId,
                          decoration: const InputDecoration(labelText: 'Room'),
                          items: [
                            const DropdownMenuItem<int?>(
                              value: null,
                              child: Text('Unassigned'),
                            ),
                            ..._rooms.map((room) {
                              return DropdownMenuItem<int?>(
                                value: room.id,
                                child: Text(room.roomName),
                              );
                            }),
                          ],
                          onChanged: (val) =>
                              setDialogState(() => selectedRoomId = val),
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
                              initialDate: selectedDate != null
                                  ? DateTime.parse(selectedDate!)
                                  : DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime.now(),
                            );
                            if (date != null) {
                              setDialogState(() {
                                selectedDate = DateFormat(
                                  'yyyy-MM-dd',
                                ).format(date);
                              });
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Purchase Date',
                              suffixIcon: Icon(Icons.calendar_today),
                            ),
                            child: Text(
                              selectedDate ?? 'Select date',
                              style: TextStyle(
                                color: selectedDate != null
                                    ? AppTheme.textPrimary
                                    : AppTheme.textHint,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: priceController,
                          decoration: const InputDecoration(
                            labelText: 'Value (VND)',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: selectedStatus,
                          decoration: const InputDecoration(
                            labelText: 'Status',
                          ),
                          items: Device.statuses.map((s) {
                            return DropdownMenuItem(value: s, child: Text(s));
                          }).toList(),
                          onChanged: (val) =>
                              setDialogState(() => selectedStatus = val!),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: noteController,
                          decoration: const InputDecoration(labelText: 'Notes'),
                          maxLines: 2,
                        ),
                      ],
                    ),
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
                      final newDevice = Device(
                        id: device?.id,
                        name: nameController.text.trim(),
                        code: codeController.text.trim(),
                        category: selectedCategory,
                        roomId: selectedRoomId,
                        quantity: int.parse(quantityController.text),
                        purchaseDate: selectedDate,
                        price: priceController.text.isNotEmpty
                            ? double.tryParse(priceController.text)
                            : null,
                        status: selectedStatus,
                        note: noteController.text.trim().isEmpty
                            ? null
                            : noteController.text.trim(),
                      );

                      try {
                        if (isEdit) {
                          await DatabaseHelper.instance.updateDevice(newDevice);
                        } else {
                          await DatabaseHelper.instance.insertDevice(newDevice);
                        }
                        if (!context.mounted) {
                          return;
                        }
                        final messenger = ScaffoldMessenger.of(context);
                        Navigator.pop(context);
                        _loadData();
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              isEdit ? 'Device updated' : 'Device added',
                            ),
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
                  child: Text(isEdit ? 'Update' : 'Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _deleteDevice(Device device) async {
    final confirm = await ConfirmDialog.show(
      context,
      title: 'Delete Device',
      content: 'Are you sure you want to delete "${device.name}"?',
      confirmText: 'Delete',
      confirmColor: AppTheme.errorColor,
    );

    if (confirm == true && device.id != null) {
      await DatabaseHelper.instance.deleteDevice(device.id!);
      if (mounted) {
        Navigator.pop(context);
        _loadData();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Device deleted')));
      }
    }
  }
}
