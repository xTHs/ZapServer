import 'package:flutter/material.dart';

class CancelServiceDialog extends StatefulWidget {
  final Function(String) onConfirm;

  const CancelServiceDialog({
    super.key,
    required this.onConfirm,
  });

  @override
  State<CancelServiceDialog> createState() => _CancelServiceDialogState();
}

class _CancelServiceDialogState extends State<CancelServiceDialog> {
  late TextEditingController _reasonController;
  final List<String> _presetReasons = [
    'Cliente não respondeu',
    'Mudança de horário',
    'Problema técnico',
    'Outro motivo',
  ];

  @override
  void initState() {
    super.initState();
    _reasonController = TextEditingController();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      title: const Text('Cancelar Serviço'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Selecione ou descreva o motivo do cancelamento:',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            ..._presetReasons.map((reason) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GestureDetector(
                  onTap: () {
                    _reasonController.text = reason;
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _reasonController.text == reason
                            ? Colors.blue
                            : Colors.grey[300]!,
                        width: _reasonController.text == reason ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      color: _reasonController.text == reason
                          ? Colors.blue.withOpacity(0.05)
                          : Colors.transparent,
                    ),
                    child: Text(
                      reason,
                      style: TextStyle(
                        fontSize: 13,
                        color: _reasonController.text == reason
                            ? Colors.blue
                            : Colors.grey[700],
                        fontWeight: _reasonController.text == reason
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
            const SizedBox(height: 12),
            TextField(
              controller: _reasonController,
              decoration: InputDecoration(
                hintText: 'Ou descreva outro motivo...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
              maxLines: 3,
              minLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Voltar'),
        ),
        ElevatedButton(
          onPressed: _reasonController.text.isEmpty
              ? null
              : () {
                  widget.onConfirm(_reasonController.text);
                  Navigator.pop(context);
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
          ),
          child: const Text(
            'Cancelar Serviço',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }
}
