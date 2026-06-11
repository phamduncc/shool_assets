import 'package:flutter/material.dart';
import '../helpers/database_helper.dart';
import '../models/room_model.dart';
import '../models/device_model.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

class RoomScreen extends StatefulWidget {
  const RoomScreen({super.key});

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  List<Room> _rooms = [];
  Map<int, int> _deviceCounts = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final rooms = await DatabaseHelper.instance.getAllRooms();
    final Map<int, int> counts = {};
    for (final room in rooms) {
      if (room.id != null) {
        counts[room.id!] = await DatabaseHelper.instance.getDeviceCountByRoom(room.id!);
      }
    }
    setState(() {
      _rooms = rooms;
      _deviceCounts = counts;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(
        title: 'Phòng',
        showBackButton: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _rooms.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.meeting_room,
                  title: 'Chưa có phòng',
                  subtitle: 'Nhấn nút + để thêm phòng mới',
                  actionLabel: 'Thêm phòng',
                  onAction: () => _showAddEditDialog(),
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                    itemCount: _rooms.length,
                    itemBuilder: (context, index) {
                      return _buildRoomCard(_rooms[index]);
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildRoomCard(Room room) {
    final deviceCount = _deviceCounts[room.id] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          onTap: () => _showRoomDetail(room, deviceCount),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.meeting_room, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        room.roomName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Mã: ${room.roomCode}',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      if (room.location != null && room.location!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Row(
                            children: [
                              const Icon(Icons.location_on, size: 14, color: AppTheme.textSecondary),
                              const SizedBox(width: 4),
                              Text(
                                room.location!,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (room.manager != null && room.manager!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Row(
                            children: [
                              const Icon(Icons.person, size: 14, color: AppTheme.textSecondary),
                              const SizedBox(width: 4),
                              Text(
                                room.manager!,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: deviceCount > 0
                        ? AppTheme.primaryColor.withValues(alpha: 0.1)
                        : AppTheme.textHint.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$deviceCount',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: deviceCount > 0 ? AppTheme.primaryColor : AppTheme.textSecondary,
                        ),
                      ),
                      Text(
                        'Thiết bị',
                        style: TextStyle(
                          fontSize: 10,
                          color: deviceCount > 0 ? AppTheme.primaryColor : AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showRoomDetail(Room room, int deviceCount) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return FutureBuilder<List<Device>>(
          future: room.id != null ? DatabaseHelper.instance.getDevicesByRoom(room.id!) : Future.value([]),
          builder: (context, snapshot) {
            final devices = snapshot.data ?? [];

            return DraggableScrollableSheet(
              initialChildSize: 0.6,
              maxChildSize: 0.9,
              minChildSize: 0.4,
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
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.meeting_room, color: Colors.white, size: 28),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  room.roomName,
                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  'Mã: ${room.roomCode}',
                                  style: const TextStyle(color: AppTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (room.location != null)
                        _buildInfoRow(Icons.location_on, 'Vị trí', room.location!),
                      if (room.manager != null)
                        _buildInfoRow(Icons.person, 'Người phụ trách', room.manager!),
                      _buildInfoRow(Icons.devices, 'Số thiết bị', '$deviceCount'),
                      const Divider(height: 32),
                      if (devices.isNotEmpty) ...[
                        const Text(
                          'Danh sách thiết bị',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        ...devices.map((device) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.scaffoldBackground,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    AppTheme.getCategoryIcon(device.category),
                                    color: AppTheme.getStatusColor(device.status),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(device.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                        Text('SL: ${device.quantity}', style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                                      ],
                                    ),
                                  ),
                                  StatusBadge(status: device.status, fontSize: 10),
                                ],
                              ),
                            )),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.pop(context);
                                _showAddEditDialog(room: room);
                              },
                              icon: const Icon(Icons.edit),
                              label: const Text('Sửa'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _deleteRoom(room),
                              icon: const Icon(Icons.delete),
                              label: const Text('Xóa'),
                              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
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
          Text('$label:', style: const TextStyle(color: AppTheme.textSecondary)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600), textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddEditDialog({Room? room}) async {
    final isEdit = room != null;
    final nameController = TextEditingController(text: room?.roomName ?? '');
    final codeController = TextEditingController(text: room?.roomCode ?? '');
    final managerController = TextEditingController(text: room?.manager ?? '');
    final locationController = TextEditingController(text: room?.location ?? '');
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEdit ? 'Sửa phòng' : 'Thêm phòng'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Tên phòng *'),
                    validator: (v) => v?.isEmpty ?? true ? 'Vui lòng nhập tên phòng' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: codeController,
                    decoration: const InputDecoration(labelText: 'Mã phòng *'),
                    validator: (v) => v?.isEmpty ?? true ? 'Vui lòng nhập mã phòng' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: managerController,
                    decoration: const InputDecoration(labelText: 'Người phụ trách'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: locationController,
                    decoration: const InputDecoration(labelText: 'Vị trí'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final newRoom = Room(
                    id: room?.id,
                    roomName: nameController.text.trim(),
                    roomCode: codeController.text.trim(),
                    manager: managerController.text.trim().isEmpty ? null : managerController.text.trim(),
                    location: locationController.text.trim().isEmpty ? null : locationController.text.trim(),
                  );

                  try {
                    if (isEdit) {
                      await DatabaseHelper.instance.updateRoom(newRoom);
                    } else {
                      await DatabaseHelper.instance.insertRoom(newRoom);
                    }
                    if (mounted) {
                      Navigator.pop(context);
                      _loadData();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(isEdit ? 'Đã cập nhật phòng' : 'Đã thêm phòng')),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Lỗi: $e'), backgroundColor: AppTheme.errorColor),
                      );
                    }
                  }
                }
              },
              child: Text(isEdit ? 'Cập nhật' : 'Thêm'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteRoom(Room room) async {
    final confirm = await ConfirmDialog.show(
      context,
      title: 'Xóa phòng',
      content: 'Bạn có chắc chắn muốn xóa "${room.roomName}"? Thiết bị trong phòng sẽ không bị xóa.',
      confirmText: 'Xóa',
      confirmColor: AppTheme.errorColor,
    );

    if (confirm == true && room.id != null) {
      await DatabaseHelper.instance.deleteRoom(room.id!);
      if (mounted) {
        Navigator.pop(context);
        _loadData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xóa phòng')),
        );
      }
    }
  }
}
