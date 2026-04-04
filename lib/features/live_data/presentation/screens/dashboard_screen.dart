import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../connection/presentation/providers/connection_provider.dart';
import '../../../connection/presentation/providers/connection_state.dart';
import '../../../diagnostics/presentation/providers/dtc_providers.dart';
import '../providers/live_data_providers.dart';
import '../widgets/dashboard_gauge.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(connectionProvider);
    final themeMode = ref.watch(themeProvider);
    final isConnected = connectionState.status == ConnectionStatus.connected;

    // Start polling when screen is active, only if connected
    if (isConnected) {
      ref.watch(pollingControllerProvider);
    }

    // Monitor connection state for dropouts
    ref.listen(connectionProvider, (previous, next) {
      if (next.status == ConnectionStatus.disconnected ||
          next.status == ConnectionStatus.error) {
        if (ModalRoute.of(context)?.isCurrent == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Connection Lost: ${next.errorMessage ?? "Disconnected"}',
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    });

    final rpmAsync = ref.watch(rpmProvider);
    final speedAsync = ref.watch(speedProvider);
    final coolantAsync = ref.watch(coolantTempProvider);
    final batteryAsync = ref.watch(batteryVoltageProvider);

    // Watch for diagnostics codes to display an error button at the end
    final dtcAsync = ref.watch(storedDtcProvider);
    final errorCount = dtcAsync.valueOrNull?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Dashboard'),
        actions: [
          IconButton(
            icon: Icon(themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              ref.read(themeProvider.notifier).toggleTheme();
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              context.push('/settings');
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              context.push('/profile');
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Top Down Slider (Detailed View)
            ExpansionTile(
              title: const Text('Detailed View'),
              leading: const Icon(Icons.info_outline, color: AppColors.primary),
              collapsedBackgroundColor: AppColors.surfaceLight,
              backgroundColor: AppColors.surfaceLight,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              collapsedShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _DetailRow(
                        title: 'Connection Status',
                        value: isConnected ? 'Connected' : 'Disconnected',
                        valueColor: isConnected
                            ? AppColors.success
                            : AppColors.error,
                      ),
                      const Divider(color: Colors.white24),
                      _DetailRow(
                        title: 'Raw RPM',
                        value:
                            '${rpmAsync.valueOrNull?.toStringAsFixed(0) ?? "--"} rev/min',
                      ),
                      _DetailRow(
                        title: 'Raw Speed',
                        value:
                            '${speedAsync.valueOrNull?.toStringAsFixed(1) ?? "--"} km/h',
                      ),
                      _DetailRow(
                        title: 'Coolant Temp',
                        value:
                            '${coolantAsync.valueOrNull?.toStringAsFixed(1) ?? "--"} °C',
                      ),
                      _DetailRow(
                        title: 'Battery Voltage',
                        value:
                            '${batteryAsync.valueOrNull?.toStringAsFixed(1) ?? "--"} V',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Gauges Row
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: isConnected
                        ? 1.0
                        : 0.2, // Grey out if not connected
                    child: IgnorePointer(
                      ignoring:
                          !isConnected, // Prevent interaction when offline
                      child: SingleChildScrollView(
                        child: Wrap(
                          spacing: 24,
                          runSpacing: 24,
                          alignment: WrapAlignment.center,
                          children: [
                            DashboardGauge(
                              title: 'RPM',
                              value: rpmAsync.valueOrNull ?? 0,
                              min: 0,
                              max: 8000,
                              unit: 'rev/min',
                              needleColor: AppColors.primary,
                            ),
                            DashboardGauge(
                              title: 'SPEED',
                              value: speedAsync.valueOrNull ?? 0,
                              min: 0,
                              max: 220,
                              unit: 'km/h',
                              needleColor: AppColors.secondary,
                            ),
                            DashboardGauge(
                              title: 'COOLANT',
                              value: coolantAsync.valueOrNull ?? 0,
                              min: 0,
                              max: 120,
                              unit: '°C',
                              needleColor: Colors.redAccent,
                            ),
                            DashboardGauge(
                              title: 'BATTERY',
                              value: batteryAsync.valueOrNull ?? 0,
                              min: 8,
                              max: 18,
                              unit: 'V',
                              needleColor: Colors.greenAccent,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // "No Device Connected" Overlay
                  if (!isConnected)
                    Card(
                      color: AppColors.surface,
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: AppColors.primary.withValues(alpha: 0.5),
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32.0,
                          vertical: 24.0,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.link_off,
                              color: AppColors.error,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No Device Connected',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () => context.push('/connection'),
                              icon: const Icon(Icons.bluetooth),
                              label: const Text('Connect OBD-II Scanner'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // End of screen Error button directed to diagnostics
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.push('/diagnostics'),
                icon: Icon(
                  errorCount > 0
                      ? Icons.warning_amber_rounded
                      : Icons.check_circle_outline,
                ),
                label: Text(
                  errorCount > 0
                      ? 'Detected $errorCount Error${errorCount > 1 ? 's' : ''}'
                      : 'No Errors Detected (View Diagnostics)',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: errorCount > 0
                      ? AppColors.error
                      : AppColors.success,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String title;
  final String value;
  final Color? valueColor;

  const _DetailRow({required this.title, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 16)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: valueColor ?? Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
        ],
      ),
    );
  }
}
