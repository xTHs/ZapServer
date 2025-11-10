import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';

class ServiceDetailPage extends StatelessWidget {
  final Map<String, dynamic> service;

  const ServiceDetailPage({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConsColors.background,
      appBar: AppBar(
        backgroundColor: ConsColors.primary,
        title: const Text(
          TTexts.serviceDetailsTitle,
          style: TextStyle(
            color: ConsColors.blackText,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: ConsColors.blackText),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              service['title'],
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getStatusColor(service['status']),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                service['status'],
                style: const TextStyle(
                  color: ConsColors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            const Text(
              TTexts.descriptionLabel,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              service['description'],
              style: const TextStyle(fontSize: 16),
            ),
            
            const SizedBox(height: 24),
            
            const Text(
              TTexts.createdAtLabel,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _formatDate(service['createdAt']),
              style: const TextStyle(fontSize: 16),
            ),
            
            const SizedBox(height: 24),
            
            Row(
              children: [
                const Text(
                  TTexts.categoryLabel,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: ConsColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    service['category'],
                    style: const TextStyle(
                      fontSize: 14,
                      color: ConsColors.blackText,
                    ),
                  ),
                ),
              ],
            ),
            
            const Spacer(),
            
            if (service['status'] != TTexts.statusCompleted)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    _showCancelDialog(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ConsColors.red,
                    foregroundColor: ConsColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(TTexts.cancelOrderButton),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Aberto':
        return ConsColors.blue;
      case 'Em andamento':
        return ConsColors.orange;
      case 'Concluído':
        return ConsColors.green;
      default:
        return ConsColors.gray;
    }
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(TTexts.cancelOrderTitle),
        content: const Text(TTexts.cancelOrderMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(TTexts.no),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(TTexts.orderCancelledSuccess),
                  backgroundColor: ConsColors.red,
                ),
              );
            },
            child: const Text(TTexts.yes),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} às ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}