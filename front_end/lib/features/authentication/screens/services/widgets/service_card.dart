import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import '../../service_detail/service_detail_page.dart';

class ServiceCard extends StatelessWidget {
  final Map<String, dynamic> service;

  const ServiceCard({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ServiceDetailPage(service: service),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    service['title'],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(service['status']),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    service['status'],
                    style: const TextStyle(
                      fontSize: 12,
                      color: ConsColors.white,
                    ),
                  ),
                ),
              ],
              ),
              const SizedBox(height: 8),
              Text(
              service['description'],
              style: const TextStyle(
                fontSize: 14,
                color: ConsColors.gray,
              ),
              ),
              const SizedBox(height: 8),
              Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: ConsColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                service['category'],
                style: const TextStyle(
                  fontSize: 12,
                  color: ConsColors.blackText,
                ),
              ),
              ),
            ],
          ),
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
}