import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import 'widgets/glass_card.dart';

class LogEntry {
  final DateTime time;
  final String title;
  final String message;
  final IconData icon;

  LogEntry({required this.time, required this.title, required this.message, required this.icon});
}

class LogScreen extends StatelessWidget {
  const LogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Örnek log verileri (Gerçek projede DB'den gelecek)
    final logs = [
      LogEntry(time: DateTime.now().subtract(const Duration(minutes: 5)), title: "Don Uyarısı", message: "Sıcaklık 4°C altına düştü.", icon: Icons.ac_unit),
      LogEntry(time: DateTime.now().subtract(const Duration(hours: 1)), title: "Sulama Tamamlandı", message: "Röle 3 kapatıldı.", icon: Icons.water_drop),
      LogEntry(time: DateTime.now().subtract(const Duration(hours: 3)), title: "Sistem Başlatıldı", message: "NodeMCU bağlantısı sağlandı.", icon: Icons.power),
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Sistem Günlüğü', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: logs.length,
        itemBuilder: (context, index) {
          final log = logs[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(log.icon, color: AppColors.accentMint),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(log.title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                        Text(log.message, style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Text(
                    "${log.time.hour}:${log.time.minute.toString().padLeft(2, '0')}",
                    style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
