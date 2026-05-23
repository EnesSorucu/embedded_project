import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/dashboard_provider.dart';
import '../../models/sensor_data.dart';
import 'widgets/glass_card.dart';
import 'log_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sensorData = ref.watch(dashboardProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: Stack(
        children: [
          Positioned(top: -100, right: -50, child: _buildBlurCircle(AppColors.secondaryGreen, 300)),
          Positioned(bottom: -50, left: -50, child: _buildBlurCircle(AppColors.primaryGreen, 250)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  _buildHeader(context, ref, sensorData),
                  const SizedBox(height: 30),
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      children: [
                        // 1. SENSÖRLER ÜSTTE
                        _buildSensorGrid(sensorData),
                        const SizedBox(height: 30),
                        
                        // 2. MESAJLAR/ANALİZ ALTA TAŞINDI
                        if (sensorData.activeAlerts.isNotEmpty) ...[
                          _buildAlertSection(sensorData.activeAlerts),
                          const SizedBox(height: 24),
                        ] else ...[
                          _buildInsightCard("✅ Her Şey Yolunda: Tarla koşulları şu an ideal seviyede."),
                          const SizedBox(height: 24),
                        ],
                        
                        _buildQuickStatus(sensorData),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, SensorData data) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('İzleme Paneli', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            Text('Son Güncelleme: ${data.lastUpdate.hour.toString().padLeft(2, '0')}:${data.lastUpdate.minute.toString().padLeft(2, '0')}', 
                 style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 14)),
          ],
        ),
        Row(
          children: [
            IconButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LogScreen())),
              icon: const Icon(Icons.history, color: AppColors.accentMint, size: 28),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSensorGrid(SensorData data) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.0, // Daha fazla dikey alan için 1.1'den 1.0'a çekildi
      children: [
        _buildSensorCard('Sıcaklık', '${data.temperature.toStringAsFixed(1)}°C', Icons.thermostat, data.isTempCritical),
        _buildSensorCard('Nem', '%${data.humidity.toStringAsFixed(1)}', Icons.water_drop, data.isHumCritical),
        _buildSensorCard('Basınç', '${data.pressure.toStringAsFixed(1)} hPa', Icons.speed, data.isPressureCritical),
        _buildSensorCard('Işık (LDR)', '${data.lightIntensity}', Icons.wb_sunny, data.isLightCritical),
      ],
    );
  }

  Widget _buildSensorCard(String title, String value, IconData icon, bool isCritical) {
    final statusColor = isCritical ? Colors.redAccent : Colors.greenAccent;
    
    return GlassCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: statusColor, size: 32),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 22, 
                fontWeight: FontWeight.bold, 
                color: AppColors.textPrimary,
                shadows: [
                  Shadow(color: statusColor.withValues(alpha: 0.5), blurRadius: 10),
                ],
              ),
            ),
          ),
          Text(title, style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 14)),
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildAlertSection(List<SystemAlert> alerts) {
    return Column(
      children: alerts.map((alert) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: GlassCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(alert.isCritical ? Icons.warning_amber_rounded : Icons.info_outline, color: alert.isCritical ? Colors.redAccent : AppColors.accentMint, size: 32),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(alert.title, style: GoogleFonts.outfit(color: alert.isCritical ? Colors.redAccent : AppColors.accentMint, fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(alert.message, style: GoogleFonts.outfit(color: AppColors.textPrimary, fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildInsightCard(String insight) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: AppColors.accentMint, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Text(insight, style: GoogleFonts.outfit(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatus(SensorData data) {
    int activeRelays = data.relays.where((r) => r).length;

    return GlassCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatusItem(Icons.settings_input_component, "$activeRelays Aktif Unit", "Çalışıyor"),
          _buildStatusItem(Icons.touch_app, "Manuel Kontrol", "Aktif"),
        ],
      ),
    );
  }

  Widget _buildStatusItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppColors.accentMint),
        const SizedBox(height: 8),
        Text(value, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        Text(label, style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildBlurCircle(Color color, double size) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(color: color.withValues(alpha: 0.3), shape: BoxShape.circle),
      child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50), child: Container(color: Colors.transparent)),
    );
  }
}
