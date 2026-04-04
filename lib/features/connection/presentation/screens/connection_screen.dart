import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../data/models/obd_device.dart';
import '../../data/models/connection_type.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/connection_provider.dart';
import '../providers/connection_state.dart';
import '../providers/device_providers.dart';
import '../widgets/radar_scan_widget.dart';

class ConnectionScreen extends ConsumerStatefulWidget {
  const ConnectionScreen({super.key});

  @override
  ConsumerState<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends ConsumerState<ConnectionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _ipController = TextEditingController(text: '192.168.0.10');
  final _portController = TextEditingController(text: '35000');
  final _bluetoothMacController = TextEditingController(text: '00:11:22:33:44:55');
  final _bleUuidController = TextEditingController(text: '00001101-0000-1000-8000-00805F9B34FB');

  bool _isScanning = true;
  List<ObdDevice> _discoveredDevices = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        _startScan();
      }
    });
    _startScan();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _ipController.dispose();
    _portController.dispose();
    _bluetoothMacController.dispose();
    _bleUuidController.dispose();
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();
  }

  Future<void> _startScan() async {
    setState(() => _isScanning = true);

    if (_tabController.index == 1 || _tabController.index == 2) {
      await _requestPermissions();
    }

    // Simulate scan delay based on selected tab
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isScanning = false;
        _discoveredDevices = [];
      });
    }
  }

  void _onConnectWiFi([String? ip, int? port]) {
    final targetIp = ip ?? _ipController.text;
    final targetPort = port ?? int.tryParse(_portController.text) ?? 35000;

    final device = ObdDevice(
      id: const Uuid().v4(),
      name: 'Manual WiFi Device',
      type: ConnectionType.wifi,
      host: targetIp,
      port: targetPort,
    );

    ref
        .read(savedDevicesProvider.notifier)
        .addDevice('OBD Device', targetIp, targetPort);

    ref.read(connectionProvider.notifier).connect(device);
  }

  Future<void> _onConnectBluetooth([String? macAddress]) async {
    await _requestPermissions();
    final address = macAddress ?? _bluetoothMacController.text;

    final device = ObdDevice(
      id: const Uuid().v4(),
      name: 'Bluetooth OBD Device',
      type: ConnectionType.bluetoothClassic,
      address: address,
    );

    ref.read(connectionProvider.notifier).connect(device);
  }

  Future<void> _onConnectBle([String? uuid]) async {
    await _requestPermissions();
    final address = uuid ?? _bleUuidController.text;

    final device = ObdDevice(
      id: const Uuid().v4(),
      name: 'BLE OBD Device',
      type: ConnectionType.ble,
      address: address,
    );

    ref.read(connectionProvider.notifier).connect(device);
  }

  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(connectionProvider);
    final savedDevices = ref.watch(savedDevicesProvider);

    ref.listen(connectionProvider, (previous, next) {
      if (next.status == ConnectionStatus.connected && context.mounted) {
        context.go('/dashboard');
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Connect to Vehicle'),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _startScan),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(icon: Icon(Icons.wifi), text: 'Wi-Fi'),
            Tab(icon: Icon(Icons.bluetooth), text: 'Classic'),
            Tab(icon: Icon(Icons.bluetooth_connected), text: 'BLE'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // WI-FI TAB
          _buildConnectionTab(
            context: context,
            connectionState: connectionState,
            savedDevices: savedDevices,
            manualSection: _buildWifiManualEntry(),
            onSavedDeviceTapped: (d) => _onConnectWiFi(d.host, d.port),
            scanMessage: 'Scanning for Wi-Fi OBD...',
          ),

          // BLUETOOTH CLASSIC TAB
          _buildConnectionTab(
            context: context,
            connectionState: connectionState,
            savedDevices: [], // Could filter by type
            manualSection: _buildBluetoothManualEntry(),
            onSavedDeviceTapped: (_) {},
            scanMessage: 'Scanning for Classic Bluetooth...',
          ),

          // BLE TAB
          _buildConnectionTab(
            context: context,
            connectionState: connectionState,
            savedDevices: [],
            manualSection: _buildBleManualEntry(),
            onSavedDeviceTapped: (_) {},
            scanMessage: 'Scanning for BLE Devices...',
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionTab({
    required BuildContext context,
    required SocketConnectionState connectionState,
    required List<ObdDevice> savedDevices,
    required Widget manualSection,
    required Function(ObdDevice) onSavedDeviceTapped,
    required String scanMessage,
  }) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
        child: Column(
          children: [
            Center(
              child: RadarScanWidget(
                isScanning: _isScanning ||
                    connectionState.status == ConnectionStatus.connecting,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              connectionState.status == ConnectionStatus.connecting
                  ? 'Attempting Connection...'
                  : _isScanning
                      ? scanMessage
                      : 'Scan Complete',
              style: const TextStyle(color: Colors.grey, fontSize: 16),
            ),
            if (connectionState.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    border: Border.all(color: AppColors.error),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    connectionState.errorMessage!,
                    style: const TextStyle(color: AppColors.error),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            const SizedBox(height: 32),
            if (savedDevices.isNotEmpty && !_isScanning) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'SAVED DEVICES',
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: AppColors.primary),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: savedDevices.map((device) {
                    return ListTile(
                      leading: const Icon(Icons.wifi, color: Colors.white70),
                      title: Text(
                        device.name,
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        '${device.host}:${device.port}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                      onTap: () => onSavedDeviceTapped(device),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),
            ],
            manualSection,
          ],
        ),
      ),
    );
  }

  Widget _buildWifiManualEntry() {
    return _buildManualCard(
      title: 'Manual Wi-Fi Connection',
      children: [
        _buildTextField(
          controller: _ipController,
          label: 'IP Address',
          icon: Icons.network_wifi,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _portController,
          label: 'Port',
          icon: Icons.numbers,
          isNumber: true,
        ),
        const SizedBox(height: 24),
        _buildConnectButton(onPressed: _onConnectWiFi),
      ],
    );
  }

  Widget _buildBluetoothManualEntry() {
    return _buildManualCard(
      title: 'Manual Bluetooth Connection',
      children: [
        _buildTextField(
          controller: _bluetoothMacController,
          label: 'MAC Address',
          icon: Icons.bluetooth,
        ),
        const SizedBox(height: 24),
        _buildConnectButton(onPressed: _onConnectBluetooth),
      ],
    );
  }

  Widget _buildBleManualEntry() {
    return _buildManualCard(
      title: 'Manual BLE Connection',
      children: [
        _buildTextField(
          controller: _bleUuidController,
          label: 'Device UUID',
          icon: Icons.bluetooth_connected,
        ),
        const SizedBox(height: 24),
        _buildConnectButton(onPressed: _onConnectBle),
      ],
    );
  }

  Widget _buildManualCard({required String title, required List<Widget> children}) {
    return ExpansionTile(
      title: Text(title, style: const TextStyle(color: Colors.white)),
      collapsedIconColor: Colors.grey,
      iconColor: AppColors.primary,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isNumber = false,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.grey),
        border: const OutlineInputBorder(),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }

  Widget _buildConnectButton({required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'Connect',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

